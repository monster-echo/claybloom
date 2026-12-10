# ClayBloom Audio Log (M5)

## Flow Music Attempt

- **Target**: `https://www.flowmusic.app` (via `opencli browser`)
- **Result**: Blocked by login gate (`Get free studio access` / `Continue with Google` OAuth dialog) upon submitting a prompt in the current Chrome session, which is not signed into Flow Music.
- **Fallback**: Switched to WebAudio procedural synthesis integrated through `AudioKit` (no external audio resource files added), so all 3 SFX play deterministically in Web builds and log `[SFX] <name>` to the console.

## Synthesized SFX Design (all ≤ 0.6s)

1. **`place`** (~0.11s) — 放置花盆：短促陶土「嗒」声
   - Short bandpass-filtered noise transient (center ~1100 Hz, Q=2.4, 35ms) + warm hollow ceramic sine/triangle body pitching quickly from 340 Hz → 195 Hz over 90ms.
2. **`merge`** (~0.36s) — 合并成功：清脆上扬
   - Crisp ascending marimba/bell triad arpeggio (C5 523 Hz → E5 659 Hz → G5 784 Hz, staggered by 65ms, warm sine + soft 2nd harmonic) with gentle exponential decay.
3. **`win`** (~0.52s) — 过关：两音小旋律
   - Bright, cozy two-note victory chime (G5 784 Hz for 160ms → C6 1046.5 Hz for 340ms) with subtle octave shimmer and clean envelope fade-out.
