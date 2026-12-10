#!/usr/bin/env bash
# Build iOS simulator .app for ClayBloom (no AdMob, no ATT, no CocoaPods, no signing).
#
#   STAGE=sim   ./tools/build_ios.sh   # unsigned iOS Simulator compile -> .app
#   STAGE=xcode ./tools/build_ios.sh   # stop after generating the Xcode project

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -f "$ROOT/release.env" ]]; then
	# shellcheck disable=SC1091
	source "$ROOT/release.env"
fi

STAGE="${STAGE:-sim}"
BUNDLE_ID="${BUNDLE_ID:-tech.zhongbei.claybloom}"
APP_NAME="${APP_NAME:-claybloom}"
DISPLAY_NAME="${DISPLAY_NAME:-ClayBloom}"
IOS_DEPLOYMENT_TARGET="${IOS_DEPLOYMENT_TARGET:-15.0}"
IOS_EXTRA_CXXFLAGS='$(inherited) -Wno-error=invalid-specialization -Wno-error=enum-constexpr-conversion -Wno-error=deprecated-declarations -Wno-error=deprecated-non-prototype -Wno-deprecated-builtins -Wno-nontrivial-memcall'

PKG_VERSION="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("version","1.0.0"))' "$ROOT/package.json")"
VERSION="${VERSION:-$PKG_VERSION}"
BUILD="${BUILD:-1}"
BUILD_DIR="$ROOT/build-ios-native"
PROJ_DIR="$BUILD_DIR/ios/proj"
TEMPLATE_IOS="$ROOT/native/engine/ios"
DERIVED_DATA="$ROOT/export/ios/DerivedData"

find_cocos() {
	for candidate in \
		"${COCOS:-}" \
		"/Applications/Cocos/Creator/3.8.6/CocosCreator.app/Contents/MacOS/CocosCreator" \
		"/Applications/Cocos/Creator/3.8.4/CocosCreator.app/Contents/MacOS/CocosCreator" \
		"$HOME/Applications/Cocos/Creator/3.8.6/CocosCreator.app/Contents/MacOS/CocosCreator"; do
		[[ -n "$candidate" && -x "$candidate" ]] && { echo "$candidate"; return; }
	done
}

cocos_build() {
	echo "== Cocos CLI build -> Xcode project"
	rm -rf "$BUILD_DIR"
	set +e
	"$CC_BIN" --project "$ROOT" --build "configPath=$ROOT/.tmp/build-config-ios.json"
	rc=$?
	set -e
	if [[ $rc != 36 && $rc != 0 ]]; then
		echo "Cocos CLI build failed with exit code $rc (36=ok, 32=bad params, 34=build error)" >&2
		exit 1
	fi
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

EDITOR_RES="$(dirname "$(dirname "$CC_BIN")")/Resources/resources/3d/engine/native/external"
LIB_DIRS=()
for d in ios/libs ios-m1-simulator/libs mac/libs; do
	[[ -d "$EDITOR_RES/$d" ]] && LIB_DIRS+=("$EDITOR_RES/$d")
done
if [[ ${#LIB_DIRS[@]} -gt 0 && -f "$ROOT/tools/repack_libs.py" ]]; then
	python3 "$ROOT/tools/repack_libs.py" "${LIB_DIRS[@]}"
fi

mkdir -p "$ROOT/.tmp"
RESOLVED="$ROOT/.tmp/build-config-ios.json"
python3 - "$ROOT/tools/build-config-ios.json" "$RESOLVED" "$ROOT" <<'PY'
import json, os, sys
src, dst, root = sys.argv[1:]
with open(src) as f:
    cfg = json.load(f)
splash = cfg.get('splashScreen', {}).get('logo', {})
if splash.get('image') and not os.path.isabs(splash['image']):
    splash['image'] = os.path.join(root, splash['image'])
os.makedirs(os.path.dirname(dst), exist_ok=True)
with open(dst, 'w') as f:
    json.dump(cfg, f, indent=2, ensure_ascii=False)
PY

cocos_build

plist_set() {
	local plist="$1" key="$2" value="$3"
	/usr/libexec/PlistBuddy -c "Set :$key $value" "$plist" 2>/dev/null \
		|| /usr/libexec/PlistBuddy -c "Add :$key string $value" "$plist"
}

apply_portrait_fullscreen() {
	local plist="$1"
	/usr/libexec/PlistBuddy -c "Delete :UISupportedInterfaceOrientations" "$plist" 2>/dev/null || true
	/usr/libexec/PlistBuddy -c "Add :UISupportedInterfaceOrientations array" \
		-c "Add :UISupportedInterfaceOrientations:0 string UIInterfaceOrientationPortrait" "$plist"
	/usr/libexec/PlistBuddy -c "Set :UIRequiresFullScreen true" "$plist" 2>/dev/null \
		|| /usr/libexec/PlistBuddy -c "Add :UIRequiresFullScreen bool true" "$plist"
}

if [[ -f "$TEMPLATE_IOS/Info.plist" ]]; then
	echo "== patch template Info.plist (display name, portrait)"
	plist_set "$TEMPLATE_IOS/Info.plist" CFBundleDisplayName "$DISPLAY_NAME"
	plist_set "$TEMPLATE_IOS/Info.plist" CFBundleName "$DISPLAY_NAME"
	apply_portrait_fullscreen "$TEMPLATE_IOS/Info.plist"
fi

if [[ ! -d "$PROJ_DIR" ]]; then
	echo "No Xcode proj at $PROJ_DIR" >&2
	exit 1
fi

XCODEPROJ="$(find -L "$PROJ_DIR" -maxdepth 2 -name '*.xcodeproj' -not -path '*CMakeFiles*' -type d -print -quit)"
if [[ -z "$XCODEPROJ" ]]; then
	echo "No app .xcodeproj under $PROJ_DIR" >&2
	exit 1
fi
echo "project: $XCODEPROJ"

SCHEME="$(xcodebuild -list -json -project "$XCODEPROJ" \
	| python3 -c 'import json,sys; print(json.load(sys.stdin)["project"]["schemes"][0])')"
echo "scheme: $SCHEME"

if [[ "$STAGE" == "xcode" ]]; then
	echo
	echo "STAGE=xcode: Xcode project ready at $PROJ_DIR (no compile attempted)."
	exit 0
fi

XCODE_CC_ARGS=()
if command -v ccache >/dev/null 2>&1; then
	mkdir -p "$ROOT/.tmp/ccache-bin"
	cat > "$ROOT/.tmp/ccache-bin/clang" <<'SH'
#!/usr/bin/env bash
export CCACHE_SLOPPINESS="${CCACHE_SLOPPINESS:-pch_defines,time_macros,clang_index_store}"
exec ccache /usr/bin/clang "$@"
SH
	cat > "$ROOT/.tmp/ccache-bin/clang++" <<'SH'
#!/usr/bin/env bash
export CCACHE_SLOPPINESS="${CCACHE_SLOPPINESS:-pch_defines,time_macros,clang_index_store}"
exec ccache /usr/bin/clang++ "$@"
SH
	chmod +x "$ROOT/.tmp/ccache-bin/clang" "$ROOT/.tmp/ccache-bin/clang++"
	XCODE_CC_ARGS=(CC="$ROOT/.tmp/ccache-bin/clang" CXX="$ROOT/.tmp/ccache-bin/clang++")
	echo "ccache wrappers enabled for xcodebuild"
fi

if [[ "$STAGE" == "sim" ]]; then
	echo "== patch pbxproj for arm64 Apple Silicon iOS simulator"
	PBXPROJ="$XCODEPROJ/project.pbxproj"
	python3 - "$PBXPROJ" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
s = s.replace('"VALID_ARCHS[sdk=iphonesimulator*]" = x86_64;', '"VALID_ARCHS[sdk=iphonesimulator*]" = arm64;')
s = s.replace('"EXCLUDED_ARCHS[sdk=iphonesimulator*]" = arm64;', '"EXCLUDED_ARCHS[sdk=iphonesimulator*]" = x86_64;')
s = s.replace('/external/ios/libs/', '/external/ios-m1-simulator/libs/')
open(p, 'w').write(s)
PY

	echo "== unsigned iOS simulator compile (arm64)"
	echo "command: STAGE=sim ./tools/build_ios.sh"
	rm -rf "$DERIVED_DATA"
	mkdir -p "$ROOT/export/ios"
	BUILD_ARGS=(
		-quiet
		-project "$XCODEPROJ"
		-scheme "$SCHEME"
		-configuration Release
		-sdk iphonesimulator
		-destination 'generic/platform=iOS Simulator'
		-derivedDataPath "$DERIVED_DATA"
		ARCHS=arm64
		ONLY_ACTIVE_ARCH=YES
		IPHONEOS_DEPLOYMENT_TARGET="$IOS_DEPLOYMENT_TARGET"
		MARKETING_VERSION="$VERSION"
		CURRENT_PROJECT_VERSION="$BUILD"
		OTHER_CPLUSPLUSFLAGS="$IOS_EXTRA_CXXFLAGS"
		${XCODE_CC_ARGS[@]+"${XCODE_CC_ARGS[@]}"}
		CODE_SIGNING_ALLOWED=NO
		CODE_SIGNING_REQUIRED=NO
		PRODUCT_BUNDLE_IDENTIFIER="$BUNDLE_ID"
	)
	xcodebuild "${BUILD_ARGS[@]}" build
	APP_PATH="$(find "$DERIVED_DATA" -name '*.app' -type d -print -quit)"
	if [[ -z "$APP_PATH" ]]; then
		APP_PATH="$(find "$PROJ_DIR" -name '*.app' -type d -print -quit)"
	fi
	if [[ -z "$APP_PATH" ]]; then
		echo "xcodebuild succeeded but no .app bundle found" >&2
		exit 1
	fi
	APP_BIN="$APP_PATH/$SCHEME"
	if [[ ! -x "$APP_BIN" ]]; then
		echo "simulator .app is missing executable binary: $APP_BIN" >&2
		exit 1
	fi
	echo
	echo "STAGE=sim: compile OK (no signing attempted)."
	echo "Command: STAGE=sim ./tools/build_ios.sh"
	echo "Simulator .app: $APP_PATH"
	file "$APP_BIN"
	du -sh "$APP_PATH"
	exit 0
fi

echo "Unsupported STAGE=$STAGE (supported: sim, xcode)" >&2
exit 1
