export const POT_COLORS: readonly string[] = [
    '#E4707A', // 红
    '#F2A65A', // 橙
    '#F4D06F', // 黄
    '#6FBF8B', // 绿
    '#6FA8DC', // 蓝
    '#B39DDB', // 紫
];

export const POT_COLOR_NAMES: Readonly<Record<string, string>> = {
    '#E4707A': 'red',
    '#F2A65A': 'orange',
    '#F4D06F': 'yellow',
    '#6FBF8B': 'green',
    '#6FA8DC': 'blue',
    '#B39DDB': 'purple',
};

export function getPotColorName(hexColor: string): string {
    return POT_COLOR_NAMES[hexColor.toUpperCase()] ?? 'red';
}

export const TOTAL_LEVELS = 30;

export interface LevelConfig {
    level: number;
    targetBouquets: number;
    colorCount: number;
    colorPool: readonly string[];
    themeKey: string;
}

function getColorCountForLevel(level: number): number {
    if (level >= 15) return 4;
    if (level >= 6) return 5;
    return 6;
}

function getThemeKeyForLevel(level: number): string {
    const idx = Math.min(6, Math.floor((level - 1) / 5) + 1);
    return `theme_${idx}`;
}

function generateLevelConfig(level: number): LevelConfig {
    const safeLevel = Math.max(1, Math.min(TOTAL_LEVELS, Math.floor(level)));
    // Starts at 3, increases by +1 per level until stabilizing at 14 after level 10 (level 12+)
    const targetBouquets = Math.min(14, 2 + safeLevel);
    const colorCount = getColorCountForLevel(safeLevel);
    return {
        level: safeLevel,
        targetBouquets,
        colorCount,
        colorPool: POT_COLORS.slice(0, colorCount),
        themeKey: getThemeKeyForLevel(safeLevel),
    };
}

export const LEVELS: readonly LevelConfig[] = Array.from(
    { length: TOTAL_LEVELS },
    (_, i) => generateLevelConfig(i + 1),
);

export function getLevelConfig(level: number): LevelConfig {
    const safeLevel = Math.max(1, Math.min(TOTAL_LEVELS, Math.floor(level)));
    return LEVELS[safeLevel - 1];
}

export function randomPotColor(level = 1): string {
    const pool = getLevelConfig(level).colorPool;
    const idx = Math.floor(Math.random() * pool.length);
    return pool[idx];
}
