# ClayBloom Art Generation Log

Style guide: 哑光聚合物粘土 (matte polymer clay)、柔和棚拍光 (soft studio lighting)、米色系背景 (#F6F0E8)、无文字。
Output directory: `assets/resources/art/` (all ≤ 600KB).

| File | Size | Mode | File Size | Processing |
| --- | --- | --- | --- | --- |
| `bg-desk.png` | 750×1624 | RGB | 514.3 KB | Cover-crop to 750×1624, gentle blur (r=0.8) + 256-color quantize |
| `home-hero.png` | 1024×1024 | RGB | 539.4 KB | Resize to 1024×1024, optimized PNG |
| `panel-paper.png` | 512×512 | RGB | 302.4 KB | Resize to 512×512, optimized PNG (9-slice inset 64px in runtime) |
| `pot-red.png` | 256×256 | RGBA | 69.7 KB | RGB>244 → transparent, trim to opaque bbox + 6% padding |
| `pot-orange.png` | 256×256 | RGBA | 71.0 KB | RGB>244 → transparent, trim to opaque bbox + 6% padding |
| `pot-yellow.png` | 256×256 | RGBA | 70.1 KB | RGB>244 → transparent, trim to opaque bbox + 6% padding |
| `pot-green.png` | 256×256 | RGBA | 70.0 KB | RGB>244 → transparent, trim to opaque bbox + 6% padding |
| `pot-blue.png` | 256×256 | RGBA | 70.1 KB | RGB>244 → transparent, trim to opaque bbox + 6% padding |
| `pot-purple.png` | 256×256 | RGBA | 69.5 KB | RGB>244 → transparent, trim to opaque bbox + 6% padding |
| `bouquet.png` | 256×256 | RGBA | 59.0 KB | RGB>244 → transparent, trim to opaque bbox + 6% padding |

## Prompts

### 1. `bg-desk.png`
> Top-down flat-lay view of a warm beige terracotta matte polymer clay tabletop surface in soft warm cream-beige (#F6F0E8). Clean, completely uncluttered empty surface suitable as a puzzle game board background. Very subtle organic matte handcrafted clay texture with delicate tactile imperfections and gentle warm studio light falloff toward the four corners. Completely empty desk with zero objects, zero props, zero shadows from objects, zero text, zero watermarks, zero logos. Minimal tactile handcrafted ceramic and polymer clay surface aesthetic, soft diffused studio lighting.

### 2. `home-hero.png`
> Miniature handcrafted matte polymer clay flower shop diorama in a clean isometric view, matte ceramic and polymer clay aesthetic. A charming small warm wooden-toned polymer clay flower stand with tiered shelves displaying several cute rounded polymer clay flower bouquets and tiny round clay pots in pastel rose red, tangerine orange, butter yellow, sage green, sky blue, and soft lavender. Soft cozy diffused studio lighting with gentle soft shadows underneath the stand. The diorama occupies about 75 percent of the frame, centered on a completely clean, seamless solid warm beige background (#F6F0E8). Zero text, no words, no letters, no signs with writing, zero watermarks, zero logos.

### 3. `panel-paper.png`
> Flat top-down orthogonal view of a square creamy off-white thick handmade cotton paper card texture (#FBF7F2) filling the entire 1:1 square frame, with softly rounded corners and a subtle warm clay-tinted edge border (#DFD3C4) tracing just inside the edges. Smooth, flat, completely uncluttered center suitable for displaying UI text, delicate matte paper grain, matte handcrafted polymer clay aesthetic, soft even studio lighting, no drop shadow, no outer background table, no patterns, no illustrations, no icons, no text, no watermarks.

### 4. `pot-red.png`
> Single cute chubby round matte polymer clay flower pot game sprite icon in soft coral rose red (#E4707A) with a gentle rounded top rim, filled with rich warm dark brown sculpted polymer clay soil at the top opening. Handcrafted matte polymer clay style with subtle soft sculpted clay texture and soft even studio lighting, no glossy reflections. Slightly high front 3/4 camera angle so both the plump rounded pot body and the dark brown clay soil inside the rim are clearly visible. Centered single object with generous margin on all sides, completely isolated on a pure solid flat white (#FFFFFF) background. No cast shadow, no drop shadow, no floor shadow, no ground plane, no plants, no sprouts, no text.

### 5. `pot-orange.png`
> Recreate this exact same cute chubby round matte polymer clay flower pot game sprite icon from the reference image (`pot-red`), keeping the identical pot shape, proportions, rim, sculpted dark brown clay soil at the top, slightly high front 3/4 camera angle, soft studio lighting, handcrafted matte clay texture, centered placement, and generous margin, but change the entire pot body and rim color from coral red to warm tangerine orange (#F2A65A). Keep the background pure solid flat white (#FFFFFF), completely isolated, with no cast shadow, no drop shadow, no floor shadow, no ground plane, no plants, and no text.

### 6. `pot-yellow.png`
> Recreate this exact same cute chubby round matte polymer clay flower pot game sprite icon from the reference image (`pot-red`), keeping the identical pot shape, proportions, rim, sculpted dark brown clay soil at the top, slightly high front 3/4 camera angle, soft studio lighting, handcrafted matte clay texture, centered placement, and generous margin, but change the entire pot body and rim color from coral red to soft butter yellow (#F4D06F). Keep the background pure solid flat white (#FFFFFF), completely isolated, with no cast shadow, no drop shadow, no floor shadow, no ground plane, no plants, and no text.

### 7. `pot-green.png`
> Recreate this exact same cute chubby round matte polymer clay flower pot game sprite icon from the reference image (`pot-red`), keeping the identical pot shape, proportions, rim, sculpted dark brown clay soil at the top, slightly high front 3/4 camera angle, soft studio lighting, handcrafted matte clay texture, centered placement, and generous margin, but change the entire pot body and rim color from coral red to soft sage mint green (#6FBF8B). Keep the background pure solid flat white (#FFFFFF), completely isolated, with no cast shadow, no drop shadow, no floor shadow, no ground plane, no plants, and no text.

### 8. `pot-blue.png`
> Single cute chubby round matte polymer clay flower pot in soft sky periwinkle blue (#6FA8DC) with a thicker rounded rim, filled with rich warm dark brown clay soil at the top rim, handcrafted matte polymer clay texture with subtle sculpted smoothness, slightly high 3/4 front view, centered single object with generous white margin around all sides, completely isolated floating on a pure solid flat white (#FFFFFF) background, strictly no cast shadow, no drop shadow, no floor shadow, no ground plane, no plants, no text, soft even diffused studio lighting, cozy game sprite icon style.

### 9. `pot-purple.png`
> Recreate this exact same cute chubby round matte polymer clay flower pot game sprite icon from the reference image (`pot-red`), keeping the identical pot shape, proportions, thick rolled rim, sculpted dark brown clay soil at the top, slightly high front 3/4 camera angle, soft studio lighting, handcrafted matte polymer clay texture, centered placement, and generous white margin, but change the entire pot body and rim color from coral red to soft lavender purple (#B39DDB). Keep the background pure solid flat white (#FFFFFF), completely isolated, with no cast shadow, no drop shadow, no floor shadow, no ground plane, no plants, and no text.

### 10. `bouquet.png`
> Single cute miniature matte polymer clay flower bouquet wrapped in folded cream kraft paper with a tiny knotted ribbon bow, featuring cheerful rounded pastel clay blossoms in coral pink, butter yellow, and soft lavender nestled among sage green clay leaves, handcrafted matte polymer clay texture, upright slightly angled front 3/4 view, centered single object with generous white margin around all sides, completely isolated floating on a pure solid flat white (#FFFFFF) background, strictly no cast shadow, no drop shadow, no floor shadow, no ground plane, no text, soft even diffused studio lighting, cozy game sprite icon style.
