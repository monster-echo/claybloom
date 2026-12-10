export type CellState = 'empty' | 'pot' | 'bouquet';

export interface AxialCoord {
    q: number;
    r: number;
}

export interface CellCoord {
    col: number;
    row: number;
}

export interface HexCell {
    col: number;
    row: number;
    q: number;
    r: number;
    state: CellState;
    color: string | null;
}

export interface PlaceResult {
    placed: boolean;
    merged: boolean;
    mergedCells: CellCoord[];
    color: string | null;
}

export const GRID_COLS = 7;
export const GRID_ROWS = 9;
export const HEX_RADIUS = 44;
export const HEX_WIDTH = Math.sqrt(3) * HEX_RADIUS;
export const HEX_ROW_STEP = 1.5 * HEX_RADIUS;
export const HIT_MAX_DIST = 0.68 * HEX_WIDTH;

// Design resolution 750x1334 (FIXED_WIDTH on tall phones; FIXED_HEIGHT on tablets/landscape):
// Tightened HEX_RADIUS=44 so all 7x9 hex cells sit cleanly inside the flat ceramic basin of board-plate.png
// without overlapping the raised ceramic rim.
export const BOARD_CENTER_Y = -12;
export const BOARD_ORIGIN_X = -3.25 * HEX_WIDTH;
export const BOARD_ORIGIN_Y = BOARD_CENTER_Y + ((GRID_ROWS - 1) / 2) * HEX_ROW_STEP;

const AXIAL_DIRS: readonly AxialCoord[] = [
    { q: 1, r: 0 },
    { q: -1, r: 0 },
    { q: 0, r: 1 },
    { q: 0, r: -1 },
    { q: 1, r: -1 },
    { q: -1, r: 1 },
];

export function offsetToAxial(col: number, row: number): AxialCoord {
    const q = col - ((row - (row & 1)) >> 1);
    return { q, r: row };
}

export function axialToOffset(q: number, r: number): CellCoord {
    const col = q + ((r - (r & 1)) >> 1);
    return { col, row: r };
}

export class GridModel {
    public readonly cols: number = GRID_COLS;
    public readonly rows: number = GRID_ROWS;
    public readonly radius: number = HEX_RADIUS;
    private cells: HexCell[] = [];

    constructor() {
        this.reset();
    }

    public reset(): void {
        this.cells = [];
        for (let row = 0; row < this.rows; row++) {
            for (let col = 0; col < this.cols; col++) {
                const { q, r } = offsetToAxial(col, row);
                this.cells.push({
                    col,
                    row,
                    q,
                    r,
                    state: 'empty',
                    color: null,
                });
            }
        }
    }

    public inBounds(col: number, row: number): boolean {
        return col >= 0 && col < this.cols && row >= 0 && row < this.rows;
    }

    public getCell(col: number, row: number): HexCell | null {
        if (!this.inBounds(col, row)) return null;
        return this.cells[row * this.cols + col];
    }

    public getAllCells(): readonly HexCell[] {
        return this.cells;
    }

    public cellCenter(col: number, row: number): { x: number; y: number } {
        const { q, r } = offsetToAxial(col, row);
        const x = BOARD_ORIGIN_X + HEX_WIDTH * (q + r / 2);
        const y = BOARD_ORIGIN_Y - HEX_ROW_STEP * r;
        return { x, y };
    }

    public hitTest(x: number, y: number): CellCoord | null {
        let bestCol = -1;
        let bestRow = -1;
        let bestDistSq = Infinity;

        for (let row = 0; row < this.rows; row++) {
            for (let col = 0; col < this.cols; col++) {
                const c = this.cellCenter(col, row);
                const dx = x - c.x;
                const dy = y - c.y;
                const distSq = dx * dx + dy * dy;
                if (distSq < bestDistSq) {
                    bestDistSq = distSq;
                    bestCol = col;
                    bestRow = row;
                }
            }
        }

        if (bestCol < 0 || Math.sqrt(bestDistSq) > HIT_MAX_DIST) {
            return null;
        }
        return { col: bestCol, row: bestRow };
    }

    public getNeighbors(col: number, row: number): HexCell[] {
        const { q, r } = offsetToAxial(col, row);
        const result: HexCell[] = [];
        for (const d of AXIAL_DIRS) {
            const off = axialToOffset(q + d.q, r + d.r);
            const neighbor = this.getCell(off.col, off.row);
            if (neighbor) {
                result.push(neighbor);
            }
        }
        return result;
    }

    public findConnectedSameColor(col: number, row: number): HexCell[] {
        const start = this.getCell(col, row);
        if (!start || start.state !== 'pot' || !start.color) {
            return [];
        }
        const targetColor = start.color;
        const visited = new Set<number>();
        const queue: HexCell[] = [start];
        const group: HexCell[] = [];
        visited.add(start.row * this.cols + start.col);

        while (queue.length > 0) {
            const cur = queue.shift()!;
            group.push(cur);
            for (const nb of this.getNeighbors(cur.col, cur.row)) {
                const key = nb.row * this.cols + nb.col;
                if (!visited.has(key) && nb.state === 'pot' && nb.color === targetColor) {
                    visited.add(key);
                    queue.push(nb);
                }
            }
        }
        return group;
    }

    public placePot(col: number, row: number, color: string): PlaceResult {
        const cell = this.getCell(col, row);
        if (!cell || cell.state !== 'empty') {
            return { placed: false, merged: false, mergedCells: [], color: null };
        }

        cell.state = 'pot';
        cell.color = color;

        const group = this.findConnectedSameColor(col, row);
        if (group.length >= 3) {
            const mergedCells = group.map((c) => ({ col: c.col, row: c.row }));
            for (const c of group) {
                c.state = 'bouquet';
            }
            for (const c of group) {
                c.state = 'empty';
                c.color = null;
            }
            return { placed: true, merged: true, mergedCells, color };
        }

        return { placed: true, merged: false, mergedCells: [], color };
    }

    public getEmptyCells(): HexCell[] {
        return this.cells.filter((c) => c.state === 'empty');
    }

    public getEmptyCount(): number {
        let count = 0;
        for (const c of this.cells) {
            if (c.state === 'empty') count++;
        }
        return count;
    }

    public clearRandomOccupied(count: number): CellCoord[] {
        const occupied = this.cells.filter((c) => c.state === 'pot');
        const cleared: CellCoord[] = [];
        for (let i = 0; i < count && occupied.length > 0; i++) {
            const idx = Math.floor(Math.random() * occupied.length);
            const chosen = occupied.splice(idx, 1)[0];
            chosen.state = 'empty';
            chosen.color = null;
            cleared.push({ col: chosen.col, row: chosen.row });
        }
        return cleared;
    }

    /**
     * Checks fail condition:
     * - 0 empty cells => deadlocked
     * - <= 2 empty cells and remaining tray pots cannot form any merge when filling them => deadlocked
     */
    public isDeadlocked(trayColors: (string | null)[]): boolean {
        const empties = this.getEmptyCells();
        if (empties.length === 0) return true;
        if (empties.length > 2) return false;

        const activeColors = trayColors.filter((c): c is string => Boolean(c));
        if (activeColors.length === 0) return false;

        // Check if any sequence of placing up to empties.length pots from activeColors triggers a >= 3 match
        if (activeColors.length < empties.length) {
            return false;
        }

        const canEscape = (remainingEmpties: HexCell[], remainingColors: string[]): boolean => {
            if (remainingEmpties.length === 0 || remainingColors.length === 0) {
                return false;
            }
            for (let ei = 0; ei < remainingEmpties.length; ei++) {
                const cell = remainingEmpties[ei];
                const seenColor = new Set<string>();
                for (let ci = 0; ci < remainingColors.length; ci++) {
                    const color = remainingColors[ci];
                    if (seenColor.has(color)) continue;
                    seenColor.add(color);

                    cell.state = 'pot';
                    cell.color = color;
                    const groupSize = this.findConnectedSameColor(cell.col, cell.row).length;
                    let escaped = groupSize >= 3;
                    if (!escaped && remainingEmpties.length > 1) {
                        const nextEmpties = remainingEmpties.filter((_, idx) => idx !== ei);
                        const nextColors = remainingColors.filter((_, idx) => idx !== ci);
                        escaped = canEscape(nextEmpties, nextColors);
                    }
                    cell.state = 'empty';
                    cell.color = null;

                    if (escaped) return true;
                }
            }
            return false;
        };

        return !canEscape(empties, activeColors);
    }
}
