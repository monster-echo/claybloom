#!/usr/bin/env bash
# Build Android APK / AAB for ClayBloom (no AdMob SDK; AdService remains stub).
#
#   STAGE=debug   ./tools/build_android.sh   # debug APK -> export/android/claybloom-debug.apk
#   STAGE=release ./tools/build_android.sh   # signed bundleRelease AAB

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -f "$ROOT/release.env" ]]; then
	# shellcheck disable=SC1091
	source "$ROOT/release.env"
fi

STAGE="${STAGE:-debug}"
TARGET_SDK="${TARGET_SDK:-36}"
MIN_SDK="${MIN_SDK:-24}"
COMPILE_SDK="${COMPILE_SDK:-36}"
APP_ABI="${APP_ABI:-arm64-v8a}"
APP_NAME="${APP_NAME:-claybloom}"
DISPLAY_NAME="${DISPLAY_NAME:-ClayBloom}"
PACKAGE_ID="${PACKAGE_ID:-tech.zhongbei.claybloom}"
KEY_PASS="${KEY_PASS:-${KEYSTORE_PASS:-}}"

PKG_VERSION="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("version","1.0.0"))' "$ROOT/package.json")"
VERSION="${VERSION:-$PKG_VERSION}"
BUILD="${BUILD:-1}"
BUILD_DIR="$ROOT/build-android"
PROJ_DIR="$BUILD_DIR/android/proj"
OUT_DIR="$ROOT/export/android"

find_cocos() {
	for candidate in \
		"${COCOS:-}" \
		"/Applications/Cocos/Creator/3.8.6/CocosCreator.app/Contents/MacOS/CocosCreator" \
		"/Applications/Cocos/Creator/3.8.4/CocosCreator.app/Contents/MacOS/CocosCreator" \
		"$HOME/Applications/Cocos/Creator/3.8.6/CocosCreator.app/Contents/MacOS/CocosCreator"; do
		[[ -n "$candidate" && -x "$candidate" ]] && { echo "$candidate"; return; }
	done
}

CC_BIN="$(find_cocos || true)"
if [[ -z "$CC_BIN" ]]; then
	echo "Cocos Creator 3.8.x not found. Set COCOS=/path/to/CocosCreator binary." >&2
	exit 1
fi

patch_engine_headers() {
	local header
	header="$(dirname "$(dirname "$CC_BIN")")/Resources/resources/3d/engine/native/cocos/core/event/EventTarget.h"
	if [[ -f "$header" ]] && grep -q -- '->template addEventListener(' "$header"; then
		sed -i.bak 's/->template addEventListener(/->addEventListener(/g' "$header" \
			&& rm -f "$header.bak"
		echo "patched engine header for new clang: $header"
	fi
}
patch_engine_headers

echo "== resolve Android SDK/NDK for Cocos"
ANDROID_SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
ANDROID_NDK="${ANDROID_NDK:-$(find "$ANDROID_SDK/ndk" -maxdepth 1 -mindepth 1 -type d 2>/dev/null | sort -V | awk -F/ '$NF + 0 <= 27.99' | tail -1 || true)}"
if [[ -z "$ANDROID_NDK" ]]; then
	ANDROID_NDK="$(find "$ANDROID_SDK/ndk" -maxdepth 1 -mindepth 1 -type d 2>/dev/null | sort -V | tail -1 || true)"
	[[ -n "$ANDROID_NDK" ]] && echo "::warning::only NDK r28+ found; Cocos 3.8.x supports up to r27 — build may fail"
fi
if [[ ! -d "$ANDROID_SDK" ]]; then
	echo "Android SDK not found at $ANDROID_SDK (set ANDROID_HOME)" >&2
	exit 1
fi
if [[ -z "$ANDROID_NDK" ]]; then
	echo "No Android NDK under $ANDROID_SDK/ndk" >&2
	exit 1
fi
echo "sdk: $ANDROID_SDK"
echo "ndk: $ANDROID_NDK"

RESOLVED="$ROOT/.tmp/build-config-android.json"
mkdir -p "$ROOT/.tmp"
python3 - "$ROOT/tools/build-config-android.json" "$RESOLVED" \
	"$ANDROID_SDK" "$ANDROID_NDK" "$ROOT" <<'PY'
import json, os, sys
src, dst, sdk, ndk, root = sys.argv[1:]
with open(src) as f:
    cfg = json.load(f)
splash = cfg.get('splashScreen', {}).get('logo', {})
if splash.get('image') and not os.path.isabs(splash['image']):
    splash['image'] = os.path.join(root, splash['image'])
android = cfg.setdefault('packages', {}).setdefault('android', {})
android['sdkPath'] = sdk
android['ndkPath'] = ndk
os.makedirs(os.path.dirname(dst), exist_ok=True)
with open(dst, 'w') as f:
    json.dump(cfg, f, indent=2, ensure_ascii=False)
PY

echo "== Cocos CLI build -> Gradle project"
rm -rf "$BUILD_DIR"
set +e
"$CC_BIN" --project "$ROOT" --build "configPath=$RESOLVED"
rc=$?
set -e
if [[ $rc != 36 && $rc != 0 ]]; then
	echo "Cocos CLI build failed with exit code $rc (36=ok, 32=bad params, 34=build error)" >&2
	exit 1
fi
if [[ ! -d "$PROJ_DIR" ]]; then
	echo "No Gradle project at $PROJ_DIR" >&2
	exit 1
fi
echo "project: $PROJ_DIR"

sed -i.bak "s/classpath 'com.android.tools.build:gradle:8.0.2'/classpath 'com.android.tools.build:gradle:8.13.0'/" \
	"$PROJ_DIR/build.gradle" && rm -f "$PROJ_DIR/build.gradle.bak"
echo "AGP: 8.13.0"

GRADLE_PROPS="$PROJ_DIR/gradle.properties"
touch "$GRADLE_PROPS"
set_prop() {
	if grep -q "^$1=" "$GRADLE_PROPS"; then
		sed -i.bak "s|^$1=.*|$1=$2|" "$GRADLE_PROPS" && rm -f "$GRADLE_PROPS.bak"
	else
		printf '%s=%s\n' "$1" "$2" >> "$GRADLE_PROPS"
	fi
}

echo "== patch gradle.properties / manifest"
set_prop PROP_TARGET_SDK_VERSION "$TARGET_SDK"
set_prop PROP_MIN_SDK_VERSION "$MIN_SDK"
set_prop PROP_APP_ABI "$APP_ABI"
set_prop PROP_COMPILE_SDK_VERSION "$COMPILE_SDK"
if [[ -f "$PROJ_DIR/gradle/wrapper/gradle-wrapper.properties" ]]; then
	sed -i.bak 's|gradle-8\.0\.2-bin.zip|gradle-8.13-bin.zip|' "$PROJ_DIR/gradle/wrapper/gradle-wrapper.properties" \
		&& rm -f "$PROJ_DIR/gradle/wrapper/gradle-wrapper.properties.bak"
fi

if [[ "$STAGE" == "release" ]]; then
	if [[ -z "${KEYSTORE:-}" || -z "${KEYSTORE_PASS:-}" || -z "${KEYSTORE_USER:-}" ]]; then
		echo "Signing not configured: set KEYSTORE / KEYSTORE_PASS / KEYSTORE_USER" >&2
		exit 1
	fi
	set_prop RELEASE_STORE_FILE "$KEYSTORE"
	set_prop RELEASE_STORE_PASSWORD "$KEYSTORE_PASS"
	set_prop RELEASE_KEY_ALIAS "$KEYSTORE_USER"
	set_prop RELEASE_KEY_PASSWORD "$KEY_PASS"
fi

NATIVE_DIR="$(sed -n 's/^NATIVE_DIR=//p' "$GRADLE_PROPS" | head -1)"
MAIN_MANIFEST=""
for candidate in "$NATIVE_DIR/app/AndroidManifest.xml" "$PROJ_DIR/app/AndroidManifest.xml"; do
	[[ -n "$candidate" && -f "$candidate" ]] && { MAIN_MANIFEST="$candidate"; break; }
done
if [[ -z "$MAIN_MANIFEST" ]]; then
	echo "app AndroidManifest.xml not found (NATIVE_DIR=$NATIVE_DIR)" >&2
	exit 1
fi

# Set user-facing app_name in res/values/strings.xml
STRINGS_XML="$PROJ_DIR/res/values/strings.xml"
if [[ -f "$STRINGS_XML" ]]; then
	python3 - "$STRINGS_XML" "$DISPLAY_NAME" <<'PY'
import re, sys
p, name = sys.argv[1], sys.argv[2]
src = open(p).read()
dst = re.sub(
    r'(<string\s+name="app_name"[^>]*>)[^<]*(</string>)',
    rf'\g<1>{name}\g<2>',
    src,
)
open(p, "w").write(dst)
PY
	echo "strings.xml: app_name set to '$DISPLAY_NAME'"
fi

# Patch app/build.gradle and CMakeLists.txt (16KB page size, AndroidX, no AdMob)
APP_GRADLE="$NATIVE_DIR/app/build.gradle"
if [[ ! -f "$APP_GRADLE" ]]; then
	echo "app/build.gradle not found at $APP_GRADLE" >&2
	exit 1
fi
ANDROID_CMAKE="$NATIVE_DIR/CMakeLists.txt"
python3 - "$APP_GRADLE" "$ANDROID_CMAKE" <<'PY'
import shutil, sys

gradle_path, cmake_path = sys.argv[1], sys.argv[2]
src = open(gradle_path).read()

if "ANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON" not in src:
    src = src.replace(
        '"-DANDROID_ARM_NEON=TRUE"',
        '"-DANDROID_ARM_NEON=TRUE", "-DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON"',
    )
if shutil.which("ccache") and "CMAKE_CXX_COMPILER_LAUNCHER=ccache" not in src:
    src = src.replace(
        '"-DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON"',
        '"-DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON", "-DCMAKE_C_COMPILER_LAUNCHER=ccache", "-DCMAKE_CXX_COMPILER_LAUNCHER=ccache"',
    )
if "useLegacyPackaging = false" not in src and "    sourceSets.main {" in src:
    src = src.replace(
        "    sourceSets.main {",
        "    packaging {\n        jniLibs {\n            useLegacyPackaging = false\n        }\n    }\n\n    sourceSets.main {",
        1,
    )

open(gradle_path, "w").write(src)

if cmake_path and "max-page-size=16384" not in open(cmake_path).read():
    cm = open(cmake_path).read()
    cm = cm.replace(
        "add_library(${CC_LIB_NAME} SHARED ${CC_ALL_SOURCES})",
        'add_library(${CC_LIB_NAME} SHARED ${CC_ALL_SOURCES})\ntarget_link_options(${CC_LIB_NAME} PRIVATE "-Wl,-z,max-page-size=16384")',
        1,
    )
    open(cmake_path, "w").write(cm)
PY
echo "app/build.gradle & CMakeLists.txt: 16KB page size patched"

NDK_VERSION="$(basename "$ANDROID_NDK")"
set_prop PROP_NDK_VERSION "$NDK_VERSION"
sed -i.bak "s|ndkPath PROP_NDK_PATH|ndkPath PROP_NDK_PATH\n    ndkVersion PROP_NDK_VERSION|" "$APP_GRADLE" \
	&& rm -f "$APP_GRADLE.bak"
echo "app/build.gradle: ndkVersion $NDK_VERSION"

sed -i.bak "s/versionCode [0-9][0-9]*/versionCode $BUILD/" "$APP_GRADLE"
sed -i.bak "s/versionName \"[^\"]*\"/versionName \"$VERSION\"/" "$APP_GRADLE"
rm -f "$APP_GRADLE.bak"
echo "app/build.gradle: version $VERSION ($BUILD)"

# Portrait lock
if grep -q 'android:screenOrientation=' "$MAIN_MANIFEST"; then
	sed -i.bak 's/android:screenOrientation="[^"]*"/android:screenOrientation="portrait"/' \
		"$MAIN_MANIFEST" && rm -f "$MAIN_MANIFEST.bak"
	echo "manifest: portrait locked"
else
	sed -i.bak "s|android:label=\"[^\"]*\"|&\n            android:screenOrientation=\"portrait\"|" "$MAIN_MANIFEST" \
		&& rm -f "$MAIN_MANIFEST.bak" && echo "manifest: portrait attribute added"
fi

# Remove Play Billing permission (no IAP)
if ! grep -q "xmlns:tools" "$MAIN_MANIFEST"; then
	sed -i.bak 's|<manifest |<manifest xmlns:tools="http://schemas.android.com/tools" |' \
		"$MAIN_MANIFEST" && rm -f "$MAIN_MANIFEST.bak"
fi
if ! grep -q 'android:name="com.android.vending.BILLING" tools:node="remove"' "$MAIN_MANIFEST"; then
	sed -i.bak '/com.android.vending.BILLING/d' "$MAIN_MANIFEST" && rm -f "$MAIN_MANIFEST.bak"
	sed -i.bak 's|<application|    <uses-permission android:name="com.android.vending.BILLING" tools:node="remove" />\n    <application|' \
		"$MAIN_MANIFEST" && rm -f "$MAIN_MANIFEST.bak"
	echo "manifest: BILLING force-removed (tools:node=remove)"
fi

GRADLE="$PROJ_DIR/gradlew"
if [[ ! -x "$GRADLE" ]]; then
	GRADLE="gradle"
	echo "no gradlew wrapper in $PROJ_DIR, using system gradle"
fi

# Gradle 8.x requires JDK 17-21 (JDK 25 is unsupported by Gradle 8.13).
# Prefer Homebrew openjdk@17/21, then fall back to Android Studio JBR.
for candidate in \
	/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home \
	/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home \
	"/Applications/Android Studio.app/Contents/jbr/Contents/Home"; do
	if [[ -x "$candidate/bin/java" ]]; then
		export JAVA_HOME="$candidate"
		break
	fi
done
echo "JAVA_HOME: ${JAVA_HOME:-<ambient>}"

echo "== gradle $STAGE build"
rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"
if [[ "$STAGE" == "debug" ]]; then
	(cd "$PROJ_DIR" && "$GRADLE" assembleDebug --no-daemon)
	APK="$(find "$PROJ_DIR" -path '*/outputs/apk/debug/*.apk' -print -quit)"
	if [[ -z "$APK" ]]; then
		echo "assembleDebug produced no APK" >&2
		exit 1
	fi
	cp "$APK" "$OUT_DIR/$APP_NAME-debug.apk"
	echo
	echo "Debug APK: $OUT_DIR/$APP_NAME-debug.apk (dry run OK, debug signing)"
	exit 0
fi

(cd "$PROJ_DIR" && "$GRADLE" bundleRelease --no-daemon \
	-Pandroid.injected.version.code="$BUILD" \
	-Pandroid.injected.version.name="$VERSION" \
	-Pandroid.injected.signing.store.file="$KEYSTORE" \
	-Pandroid.injected.signing.store.password="$KEYSTORE_PASS" \
	-Pandroid.injected.signing.key.alias="$KEYSTORE_USER" \
	-Pandroid.injected.signing.key.password="$KEY_PASS")

AAB="$(find "$PROJ_DIR" -path '*/outputs/bundle/release/*.aab' -print -quit)"
if [[ -z "$AAB" ]]; then
	echo "bundleRelease produced no AAB" >&2
	exit 1
fi
cp "$AAB" "$OUT_DIR/$APP_NAME-release.aab"
echo
echo "AAB: $OUT_DIR/$APP_NAME-release.aab (version $VERSION build $BUILD)"
