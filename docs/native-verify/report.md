# ClayBloom M8 Native & Product Polish Verification Report

Date: 2026-12-10

## 1. M8 Changes Summary

1. **App Icons (Web / Android / iOS)**
   - Master icon generated via `generate_image` (clay bouquet + terracotta pot on warm beige `#F6F0E8`, centered ~72% subject, no text): `native/app-icon-1024.png`.
   - **Android**: Replaced default `ic_launcher.png` across `mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}` and added Adaptive Icon (`mipmap-anydpi-v26/ic_launcher.xml`, `values/ic_launcher_background.xml` with `#F6F0E8`, `drawable-xxxhdpi/ic_launcher_foreground.png` 432x432 within 66% safe zone). Default resource name `@mipmap/ic_launcher` preserved.
   - **iOS**: Replaced full `AppIcon.appiconset` (`29/40/57/58/60/80/87/114/120/180/1024.png`, opaque RGB) under `native/engine/ios/Images.xcassets/AppIcon.appiconset/`. No manual `Info.plist` key edits needed.
   - **Web**: Generated `build-templates/web-mobile/favicon.ico` and `build/web-mobile/favicon.ico` from the new icon.

2. **Native Audio (`AudioSource` Unified Path)**
   - Synthesized 3 real 16-bit 44.1kHz mono WAV SFX clips under `assets/resources/audio/`:
     - `place.wav` (0.120s, 10.6 KB): terracotta tap with short band-limited noise envelope + hollow clay body transient
     - `merge.wav` (0.320s, 28.3 KB): two-note ascending bell chime (E5 → A5)
     - `win.wav` (0.550s, 48.6 KB): three-note victory melody (C5 → E5 → G5)
   - Refactored `assets/scripts/shared/AudioKit.ts` to preload and play `audio/{place,merge,win}` via Cocos `AudioSource.playOneShot` across Web + Android + iOS, keeping `[SFX] <name>` console logs and removing the WebAudio synthesis path completely.

3. **Visual Polish (`assets/scripts/GameApp.ts`)**
   - Removed the 40-strip `HomeHeroFade` graphics overlay on the home hero card, eliminating bottom horizontal banding completely.
   - Replaced locked blank rounded boxes in the 6 greenhouse shelf slots with 18% opacity silhouettes (`Color(0x5A, 0x48, 0x3B, 46)`) of each corresponding `shelf-{1..6}` ornament sprite.

## 2. Build Verification

- **Web (`web-mobile`)**: `CocosCreator --build "platform=web-mobile;..."` → exit `36` (`build success in 3869ms`). Log: `docs/build-web.log`.
- **Android Debug APK**: `STAGE=debug ./tools/build_android.sh` → `BUILD SUCCESSFUL`, output `export/android/claybloom-debug.apk`. Log: `docs/build-android.log`.
- **iOS Simulator `.app`**: `STAGE=sim ./tools/build_ios.sh` → `STAGE=sim: compile OK`, output `build-ios-native/ios/proj/Release-iphonesimulator/claybloom-mobile.app` (arm64, 48M). Log: `docs/build-ios.log`.

## 3. Runtime Verification & Screenshots

| Platform | Target | Screenshots | Visual & Runtime Check |
| --- | --- | --- | --- |
| Web | Headless Chrome (`390x844@2x`) | `docs/native-verify/web-home.png`, `docs/native-verify/web-play.png` | Hero bottom clean (no banding), 6 shelf silhouettes at 18% opacity, real drag-to-place/merge/win flow reached `status: 'won'` with `[SFX] place`, `[SFX] merge`, `[SFX] win` logs and 0 console/page errors |
| Android | `emulator-5556` (`tech.zhongbei.claybloom`) | `docs/native-verify/android-home.png` (`android.png`), `docs/native-verify/android-icon.png` | Launcher shows new circular adaptive ClayBloom icon; home screen clean (no banding, 6 shelf silhouettes); 0 JS errors and 0 audio errors in logcat |
| iOS | Booted `iPhone 18 Pro` (`tech.zhongbei.claybloom`) | `docs/native-verify/ios-home.png` (`ios.png`), `docs/native-verify/ios-icon.png` | SpringBoard shows new rounded-square ClayBloom icon; home screen clean (no banding, 6 shelf silhouettes); 0 JS/audio errors in `simctl` logs |

## 4. Log Evidence

### Web Headless Playthrough (`place` / `merge` / `win`)
```text
Final state: { status: 'won', bouquets: 3, targetBouquets: 3, audioEvents: [ 'place', 'place', 'place', 'merge', 'win' ] }
SFX logs: [ '[SFX] place', ..., '[SFX] merge', ..., '[SFX] win' ]
Errors: []
```

### Android (`emulator-5556` logcat)
```text
JS errors: (0 JS errors)
Audio errors: (0 audio errors)
```

### iOS (`iPhone 18 Pro` Simulator `simctl` log)
```text
JS/Audio errors: (0 JS/audio errors)
```
