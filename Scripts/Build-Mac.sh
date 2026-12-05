#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
# LiveCut Ultra (Xenodimensional). Audio Unit: music effect (aumf, effect with MIDI input),
# plug-in code Xlcu, manufacturer Xeno (see CMakeLists.txt).
PRODUCT="LiveCut Ultra"; AU_TYPE="aumf"; PLUGIN_CODE="Xlcu"; MANUFACTURER_CODE="Xeno"
CMAKE_TARGET="LiveCutVariant"
BUILD_DIR="$ROOT_DIR/build-mac"; OUTPUT_DIR="$ROOT_DIR/MacBuild"
LOG_DIR="$OUTPUT_DIR/Logs"
JUCE_VERSION="8.0.15"
DEFAULT_JUCE_DIR="$ROOT_DIR/_deps/JUCE-$JUCE_VERSION"
JUCE_ARCHIVE="$ROOT_DIR/_deps/JUCE-$JUCE_VERSION.zip"
JUCE_URL="https://github.com/juce-framework/JUCE/archive/refs/tags/$JUCE_VERSION.zip"
# Explicit minimum macOS (benchmark: XenoComb/XenoRing/XenoSort/Verily), overridable.
DEPLOYMENT_TARGET="${LIVECUT_MACOS_DEPLOYMENT_TARGET:-11.0}"
UNIVERSAL_ARCHITECTURES="arm64;x86_64"
VERSION_LABEL="$(head -n 1 "$ROOT_DIR/VERSION.txt" 2>/dev/null | sed 's/[[:space:]]*$//' || true)"
[ -n "$VERSION_LABEL" ] || VERSION_LABEL="LiveCut Ultra"

mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/LiveCutUltra-Mac-Build-$(date +%Y%m%d-%H%M%S).log"
exec > >(tee -a "$LOG_FILE") 2>&1

pause_on_exit() {
    local status=$?
    echo
    if [ "$status" -eq 0 ]; then
        echo "Finished. Build log: $LOG_FILE"
    else
        echo "BUILD STOPPED with exit code $status"
        echo "Build log: $LOG_FILE"
    fi
    if [ -t 0 ]; then
        echo
        read -r -p "Press Return to close this window..." _dummy
    fi
    exit "$status"
}
trap pause_on_exit EXIT

fail() {
    echo
    echo "ERROR: $*"
    exit 1
}

find_cmake() {
    if command -v cmake >/dev/null 2>&1; then
        command -v cmake
        return 0
    fi
    for candidate in \
        "/Applications/CMake.app/Contents/bin/cmake" \
        "/opt/homebrew/bin/cmake" \
        "/usr/local/bin/cmake"; do
        if [ -x "$candidate" ]; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}

version_at_least_3_22() {
    local version="$1"
    local major minor
    major="${version%%.*}"
    minor="${version#*.}"
    minor="${minor%%.*}"
    [ "$major" -gt 3 ] || { [ "$major" -eq 3 ] && [ "$minor" -ge 22 ]; }
}

version_less_than() {
    local left="$1" right="$2"
    if command -v python3 >/dev/null 2>&1; then
        python3 - "$left" "$right" <<'PYVER'
import sys

def parts(version):
    result = []
    for item in version.split('.'):
        try:
            result.append(int(item))
        except ValueError:
            result.append(0)
    while len(result) < 3:
        result.append(0)
    return tuple(result[:3])

sys.exit(0 if parts(sys.argv[1]) < parts(sys.argv[2]) else 1)
PYVER
        return $?
    fi

    local left_major left_minor right_major right_minor
    left_major="${left%%.*}"
    left_minor="${left#*.}"
    left_minor="${left_minor%%.*}"
    right_major="${right%%.*}"
    right_minor="${right#*.}"
    right_minor="${right_minor%%.*}"
    [ "$left_major" -lt "$right_major" ] || {
        [ "$left_major" -eq "$right_major" ] && [ "$left_minor" -lt "$right_minor" ];
    }
}

prepare_juce_for_legacy_macos_sdk() {
    local source_juce="$1"
    local sdk_version="$2"
    local coreaudio="$source_juce/modules/juce_audio_devices/native/juce_CoreAudio_mac.cpp"

    [ -f "$coreaudio" ] || { echo "$source_juce"; return 0; }

    if version_less_than "$sdk_version" "14.0" \
        && grep -q 'kAudioAggregateDriftCompensationHighQuality' "$coreaudio" \
        && grep -q 'JUCE_MAC_API_VERSION_CAN_BE_BUILT (13, 0)' "$coreaudio"; then
        local compat="$ROOT_DIR/_deps/JUCE-LiveCut-macSDK-compat"
        echo "macOS SDK $sdk_version requires the JUCE CoreAudio legacy-SDK guard fix." >&2
        echo "Creating a private compatibility copy; the original JUCE tree is unchanged." >&2
        rm -rf "$compat"
        mkdir -p "$(dirname "$compat")"
        /usr/bin/ditto "$source_juce" "$compat"

        local compat_core="$compat/modules/juce_audio_devices/native/juce_CoreAudio_mac.cpp"
        /usr/bin/python3 - "$compat_core" <<'PYPATCH'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()
symbol = "kAudioAggregateDriftCompensationHighQuality"
position = source.find(symbol)
if position < 0:
    raise SystemExit("JUCE compatibility patch: target symbol not found")
start = max(0, position - 2500)
old_guard = "#if JUCE_MAC_API_VERSION_CAN_BE_BUILT (13, 0)"
relative = source[start:position].rfind(old_guard)
if relative < 0:
    raise SystemExit("JUCE compatibility patch: expected SDK guard not found")
absolute = start + relative
new_guard = "#if JUCE_MAC_API_VERSION_CAN_BE_BUILT (14, 0)"
source = source[:absolute] + new_guard + source[absolute + len(old_guard):]
path.write_text(source)
print("Applied JUCE CoreAudio legacy-SDK compatibility guard: 13.0 -> 14.0", file=sys.stderr)
PYPATCH
        echo "$compat"
        return 0
    fi

    echo "$source_juce"
}

resolve_juce() {
    local candidate
    if [ -n "${JUCE_DIR:-}" ] && [ -f "$JUCE_DIR/CMakeLists.txt" ]; then
        echo "$JUCE_DIR"
        return 0
    fi

    for candidate in \
        "$ROOT_DIR/JUCE" \
        "$HOME/Desktop/CODINGStuff/JUCE" \
        "$HOME/Desktop/CodingStuff/JUCE" \
        "$DEFAULT_JUCE_DIR" \
        "$HOME/JUCE" \
        "$HOME/Development/JUCE" \
        "$HOME/Documents/JUCE" \
        "/Users/Shared/JUCE" \
        "/Applications/JUCE"; do
        if [ -f "$candidate/CMakeLists.txt" ]; then
            echo "$candidate"
            return 0
        fi
    done

    echo "JUCE was not found in the package or usual local folders." >&2
    if [ -t 0 ]; then
        echo "Enter a JUCE source folder, or press Return to download JUCE $JUCE_VERSION." >&2
        read -r -p "JUCE folder: " manual_juce
        if [ -n "$manual_juce" ]; then
            case "$manual_juce" in
                ~/*) manual_juce="$HOME/${manual_juce#~/}" ;;
            esac
            [ -f "$manual_juce/CMakeLists.txt" ] || return 1
            echo "$manual_juce"
            return 0
        fi
    fi

    mkdir -p "$ROOT_DIR/_deps"
    if [ ! -f "$JUCE_ARCHIVE" ]; then
        command -v curl >/dev/null 2>&1 || return 1
        echo "Downloading JUCE $JUCE_VERSION from the official JUCE repository..." >&2
        curl -L --fail --retry 3 --connect-timeout 20 "$JUCE_URL" -o "$JUCE_ARCHIVE" || return 1
    fi

    rm -rf "$DEFAULT_JUCE_DIR"
    echo "Extracting JUCE..." >&2
    /usr/bin/ditto -x -k "$JUCE_ARCHIVE" "$ROOT_DIR/_deps" || return 1
    [ -f "$DEFAULT_JUCE_DIR/CMakeLists.txt" ] || return 1
    echo "$DEFAULT_JUCE_DIR"
}

verify_universal_binary() {
    local executable="$1"
    local label="$2"
    [ -f "$executable" ] || fail "$label executable was not found at $executable"
    # Xcode 27's lipo can treat a multi-architecture -verify_arch request as
    # several input files, so each architecture is verified separately.
    /usr/bin/lipo "$executable" -verify_arch arm64 \
        || fail "$label binary does not contain arm64: $executable"
    /usr/bin/lipo "$executable" -verify_arch x86_64 \
        || fail "$label binary does not contain x86_64: $executable"
    echo "$label architectures: $(/usr/bin/lipo -archs "$executable")"
}

echo "============================================================"
echo " $VERSION_LABEL - macOS build"
echo " VST3 + Audio Unit + Standalone"
echo "============================================================"
echo

[ "$(uname -s)" = "Darwin" ] || fail "This build helper must be run on macOS."

if [ -d "/Applications/Xcode.app/Contents/Developer" ]; then
    export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
fi

command -v xcodebuild >/dev/null 2>&1 || fail "Xcode is unavailable. Install Xcode, open it once, then rerun."
xcodebuild -version || fail "Xcode is installed but not ready. Open it once and allow components to install."

# The Xcode 27 project generator refuses macOS deployment targets below 12.0,
# and CMake then misleadingly reports that the C/C++ compilers are missing.
# Keep macOS 11 support with Xcode 26 or older (including Xcode 14.2).
XCODE_VERSION="$(xcodebuild -version | awk '/^Xcode / {print $2; exit}')"
XCODE_MAJOR="${XCODE_VERSION%%.*}"
case "$XCODE_MAJOR" in
    ''|*[!0-9]*) fail "Could not parse the installed Xcode version: '$XCODE_VERSION'" ;;
esac
if [ "$XCODE_MAJOR" -ge 27 ] && version_less_than "$DEPLOYMENT_TARGET" "12.0"; then
    echo "Xcode $XCODE_VERSION requires a macOS 12.0+ deployment target for Xcode projects."
    echo "Adjusting the LiveCut Ultra deployment target from $DEPLOYMENT_TARGET to 12.0."
    DEPLOYMENT_TARGET="12.0"
fi

# xcodebuild -version alone does not prove a working compiler.
if ! xcrun --sdk macosx --find clang >/dev/null 2>&1 \
   || ! xcrun --sdk macosx --find clang++ >/dev/null 2>&1; then
    echo "ERROR: Apple clang or clang++ could not be resolved through Xcode." >&2
    echo "Check the selected Xcode installation and first-launch components:" >&2
    echo "  xcode-select -p" >&2
    echo "  xcrun --sdk macosx --find clang" >&2
    echo "  xcrun --sdk macosx --find clang++" >&2
    fail "Apple compiler toolchain is unavailable."
fi

CMAKE_BIN="$(find_cmake || true)"
[ -n "$CMAKE_BIN" ] || fail "CMake 3.22+ was not found. Install it or run 'brew install cmake'."
CMAKE_VERSION="$("$CMAKE_BIN" --version | head -n 1 | awk '{print $3}')"
version_at_least_3_22 "$CMAKE_VERSION" || fail "CMake $CMAKE_VERSION is too old; LiveCut Ultra requires 3.22+."

JUCE_PATH="$(resolve_juce)" || fail "JUCE could not be located or downloaded. Set JUCE_DIR and rerun."
MACOS_SDK_VERSION="$(xcrun --sdk macosx --show-sdk-version 2>/dev/null || true)"
[ -n "$MACOS_SDK_VERSION" ] || fail "Could not determine the macOS SDK version."
JUCE_PATH="$(prepare_juce_for_legacy_macos_sdk "$JUCE_PATH" "$MACOS_SDK_VERSION")" \
    || fail "JUCE could not be prepared for the installed macOS SDK."

if [ "$(sysctl -in sysctl.proc_translated 2>/dev/null || true)" = "1" ]; then
    BUILD_ARCH="arm64"
else
    BUILD_ARCH="$(uname -m)"
fi
# Preserve the proven Xcode 14.2/legacy-SDK compatibility path. Universal
# builds use the same source and private JUCE SDK guard with two arch slices.
UNIVERSAL=0
if [ "${LIVECUT_UNIVERSAL:-0}" = "1" ]; then
    UNIVERSAL=1
    BUILD_ARCH="$UNIVERSAL_ARCHITECTURES"
    [ -x "/usr/bin/lipo" ] || fail "The lipo architecture-verification tool is unavailable."
fi
case "$BUILD_ARCH" in
    arm64|x86_64|"arm64;x86_64") ;;
    *) fail "Unsupported Mac architecture: $BUILD_ARCH" ;;
esac

CPU_COUNT="$(sysctl -n hw.logicalcpu 2>/dev/null || echo 4)"
mkdir -p "$OUTPUT_DIR"

cat <<INFO
System:
  macOS: $(sw_vers -productVersion)
  Architecture: $BUILD_ARCH
  Deployment target: macOS $DEPLOYMENT_TARGET
  Xcode: $(xcodebuild -version | tr '\n' ' ')
  macOS SDK: $MACOS_SDK_VERSION
  CMake: $CMAKE_VERSION
  JUCE: $JUCE_PATH
  Project: $ROOT_DIR
  Build: $BUILD_DIR
INFO

echo
if [ -d "$BUILD_DIR" ]; then
    echo "Removing previous LiveCut Ultra Mac build folder..."
    rm -rf "$BUILD_DIR"
fi

# The test sources are optional: hand-made zips sometimes leave them out.
# Build and run the tests only when every test source is present.
RUN_TESTS=1
for test_source in "$ROOT_DIR/tests/KernelSilenceTest.cpp" "$ROOT_DIR/tests/SubdivSmokeTest.cpp"; do
    [ -f "$test_source" ] || RUN_TESTS=0
done
if [ "$RUN_TESTS" = "1" ]; then TESTS_FLAG=ON; else TESTS_FLAG=OFF; fi

echo "Configuring Xcode project..."
CONFIGURE_ARGS=(-S "$ROOT_DIR" -B "$BUILD_DIR" -G Xcode
    -DJUCE_DIR="$JUCE_PATH"
    -DLIVECUT_BUILD_TESTS="$TESTS_FLAG"
    -DCMAKE_OSX_ARCHITECTURES="$BUILD_ARCH"
    -DCMAKE_OSX_DEPLOYMENT_TARGET="$DEPLOYMENT_TARGET")
if [ "$UNIVERSAL" = "1" ]; then
    CONFIGURE_ARGS+=(-DCMAKE_XCODE_ATTRIBUTE_ONLY_ACTIVE_ARCH=NO)
fi
"$CMAKE_BIN" "${CONFIGURE_ARGS[@]}"

if [ "$UNIVERSAL" = "1" ]; then
    CONFIGURED_ARCHITECTURES="$(sed -n 's/^CMAKE_OSX_ARCHITECTURES:[^=]*=//p' "$BUILD_DIR/CMakeCache.txt" | tail -n 1)"
    [ "$CONFIGURED_ARCHITECTURES" = "$UNIVERSAL_ARCHITECTURES" ] \
        || fail "CMake configured '$CONFIGURED_ARCHITECTURES' instead of '$UNIVERSAL_ARCHITECTURES'."
    echo "Confirmed CMake architectures: $CONFIGURED_ARCHITECTURES"
fi

echo
rm -f "$OUTPUT_DIR/DSP_TESTS.txt"
if [ "$RUN_TESTS" = "1" ]; then
    echo "Building and running the portable DSP regression tests..."
    "$CMAKE_BIN" --build "$BUILD_DIR" --config Release --target KernelSilenceTest SubdivSmokeTest
    for test_name in KernelSilenceTest SubdivSmokeTest; do
        test_exe="$(find "$BUILD_DIR" -type f -perm -u+x -name "$test_name" | head -n 1)"
        [ -n "$test_exe" ] || fail "$test_name was not built."
        "$test_exe" | tee -a "$OUTPUT_DIR/DSP_TESTS.txt" || fail "$test_name failed; see the log above."
    done
else
    echo "Skipping the portable DSP regression tests: the test sources are not in this package."
fi

echo
echo "Building Release VST3, AU and Standalone..."
if [ "$UNIVERSAL" = "1" ]; then
    "$CMAKE_BIN" --build "$BUILD_DIR" --config Release \
        --target "${CMAKE_TARGET}_VST3" "${CMAKE_TARGET}_AU" "${CMAKE_TARGET}_Standalone" \
        --parallel "$CPU_COUNT" -- \
        -arch arm64 -arch x86_64 ONLY_ACTIVE_ARCH=NO
else
    "$CMAKE_BIN" --build "$BUILD_DIR" --config Release \
        --target "${CMAKE_TARGET}_VST3" "${CMAKE_TARGET}_AU" "${CMAKE_TARGET}_Standalone" \
        --parallel "$CPU_COUNT"
fi

ARTEFACT_ROOT="$BUILD_DIR/${CMAKE_TARGET}_artefacts/Release"
VST3_SOURCE="$ARTEFACT_ROOT/VST3/$PRODUCT.vst3"
AU_SOURCE="$ARTEFACT_ROOT/AU/$PRODUCT.component"
APP_SOURCE="$ARTEFACT_ROOT/Standalone/$PRODUCT.app"

[ -d "$VST3_SOURCE" ] || fail "Expected VST3 bundle was not found at $VST3_SOURCE"
[ -d "$AU_SOURCE" ] || fail "Expected AU bundle was not found at $AU_SOURCE"
[ -d "$APP_SOURCE" ] || fail "Expected standalone app was not found at $APP_SOURCE"

if [ "$UNIVERSAL" = "1" ]; then
    echo
    echo "Verifying universal binary slices..."
    verify_universal_binary "$VST3_SOURCE/Contents/MacOS/$PRODUCT" "VST3"
    verify_universal_binary "$AU_SOURCE/Contents/MacOS/$PRODUCT" "Audio Unit"
    verify_universal_binary "$APP_SOURCE/Contents/MacOS/$PRODUCT" "Standalone"
fi

echo
echo "Applying local ad-hoc signatures..."
/usr/bin/codesign --force --deep --sign - --timestamp=none "$VST3_SOURCE"
/usr/bin/codesign --force --deep --sign - --timestamp=none "$AU_SOURCE"
/usr/bin/codesign --force --deep --sign - --timestamp=none "$APP_SOURCE"

# Same VST3 location as the Xenodimensional macOS installer (AU cannot use subfolders).
VST3_DEST="$HOME/Library/Audio/Plug-Ins/VST3/Xenodimensional/$PRODUCT"
AU_DEST="$HOME/Library/Audio/Plug-Ins/Components"
mkdir -p "$VST3_DEST" "$AU_DEST"

echo
echo "Installing current-user test plug-ins..."
rm -rf "$VST3_DEST/$PRODUCT.vst3" "$AU_DEST/$PRODUCT.component"
/usr/bin/ditto "$VST3_SOURCE" "$VST3_DEST/$PRODUCT.vst3"
/usr/bin/ditto "$AU_SOURCE" "$AU_DEST/$PRODUCT.component"

rm -rf "$OUTPUT_DIR/$PRODUCT.app"
/usr/bin/ditto "$APP_SOURCE" "$OUTPUT_DIR/$PRODUCT.app"

{
    echo "$VERSION_LABEL macOS build"
    echo "Date: $(date)"
    echo "macOS: $(sw_vers -productVersion)"
    echo "Architecture: $BUILD_ARCH"
    echo "Deployment target: macOS $DEPLOYMENT_TARGET"
    echo "Xcode: $(xcodebuild -version | tr '\n' ' ')"
    echo "macOS SDK: $MACOS_SDK_VERSION"
    echo "CMake: $CMAKE_VERSION"
    echo "JUCE path: $JUCE_PATH"
    echo
    echo "Installed:"
    echo "  $VST3_DEST/$PRODUCT.vst3"
    echo "  $AU_DEST/$PRODUCT.component"
    echo "Standalone:"
    echo "  $OUTPUT_DIR/$PRODUCT.app"
    echo
    echo "Executable architectures and SHA-256:"
    for executable in "$VST3_DEST/$PRODUCT.vst3/Contents/MacOS/$PRODUCT" \
                      "$AU_DEST/$PRODUCT.component/Contents/MacOS/$PRODUCT" \
                      "$OUTPUT_DIR/$PRODUCT.app/Contents/MacOS/$PRODUCT"; do
        echo "  $(/usr/bin/lipo -archs "$executable" 2>/dev/null || echo unknown)  $executable"
        /usr/bin/shasum -a 256 "$executable" 2>/dev/null || true
    done
    echo
    echo "Bundle signatures:"
    /usr/bin/codesign -dv --verbose=2 "$VST3_DEST/$PRODUCT.vst3" 2>&1 || true
    /usr/bin/codesign -dv --verbose=2 "$AU_DEST/$PRODUCT.component" 2>&1 || true
} > "$OUTPUT_DIR/BUILD_INFO.txt"

echo
echo "Trying Audio Unit validation (failure does not delete the build)..."
if command -v auval >/dev/null 2>&1; then
    set +e
    auval -v "$AU_TYPE" "$PLUGIN_CODE" "$MANUFACTURER_CODE" | tee "$OUTPUT_DIR/AUVAL.txt"
    AUVAL_STATUS=${PIPESTATUS[0]}
    set -e
    if [ "$AUVAL_STATUS" -eq 0 ]; then
        echo "Audio Unit validation: PASS"
    else
        echo "Audio Unit validation returned $AUVAL_STATUS; see MacBuild/AUVAL.txt."
        echo "Use 'auval -a | grep -i LiveCut' to confirm the registered AU type if needed."
    fi
else
    echo "auval was not found; skipping AU validation."
fi

echo
echo "============================================================"
echo " BUILD COMPLETE"
echo "============================================================"
echo "VST3: $VST3_DEST/$PRODUCT.vst3"
echo "AU:   $AU_DEST/$PRODUCT.component"
echo "App:  $OUTPUT_DIR/$PRODUCT.app"
