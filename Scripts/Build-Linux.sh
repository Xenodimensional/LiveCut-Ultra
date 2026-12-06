#!/bin/bash
# LiveCut Ultra - Linux build (VST3 + Standalone), DSP tests and release package.
#   Scripts/Build-Linux.sh            build, test and package into dist/
#   JUCE_DIR=/path/to/JUCE ...        use an existing JUCE tree (otherwise JUCE 8.0.15 is cloned into _deps/)
#   LIVECUT_SKIP_TESTS=1 ...          skip the DSP regression tests
# Needs: cmake 3.22+, a C++17 compiler, git, and the JUCE Linux dev packages, e.g. on Debian/Ubuntu:
#   sudo apt install build-essential cmake ninja-build git pkg-config libasound2-dev libjack-jackd2-dev \
#     libfreetype-dev libfontconfig1-dev libx11-dev libxcomposite-dev libxcursor-dev libxext-dev \
#     libxinerama-dev libxrandr-dev libxrender-dev libglu1-mesa-dev mesa-common-dev libgtk-3-dev libcurl4-openssl-dev
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PRODUCT="LiveCut Ultra"
JUCE_VERSION="8.0.15"
BUILD_DIR="$ROOT_DIR/build-linux"
DIST_DIR="$ROOT_DIR/dist"
VERSION="$(sed -n 's/^project(LiveCutVariant VERSION \([0-9.]*\).*/\1/p' "$ROOT_DIR/CMakeLists.txt")"
ARCH="$(uname -m)"
PACKAGE="LiveCut-Ultra-$VERSION-Linux-$ARCH"

if [ -z "${JUCE_DIR:-}" ]; then
    JUCE_DIR="$ROOT_DIR/_deps/JUCE-$JUCE_VERSION"
    if [ ! -f "$JUCE_DIR/CMakeLists.txt" ]; then
        echo "Fetching JUCE $JUCE_VERSION..."
        mkdir -p "$ROOT_DIR/_deps"
        git clone --depth 1 --branch "$JUCE_VERSION" https://github.com/juce-framework/JUCE.git "$JUCE_DIR"
    fi
fi

GENERATOR=()
command -v ninja >/dev/null 2>&1 && GENERATOR=(-G Ninja)
TESTS=ON
[ "${LIVECUT_SKIP_TESTS:-0}" = "1" ] && TESTS=OFF

echo "Building $PRODUCT $VERSION for Linux $ARCH (JUCE: $JUCE_DIR)"
cmake -S "$ROOT_DIR" -B "$BUILD_DIR" "${GENERATOR[@]}" \
    -DCMAKE_BUILD_TYPE=Release -DJUCE_DIR="$JUCE_DIR" -DLIVECUT_BUILD_TESTS="$TESTS"

TARGETS=(LiveCutVariant_VST3 LiveCutVariant_Standalone)
[ "$TESTS" = "ON" ] && TARGETS+=(KernelSilenceTest SubdivSmokeTest)
cmake --build "$BUILD_DIR" --config Release --parallel --target "${TARGETS[@]}"

if [ "$TESTS" = "ON" ]; then
    echo "Running DSP regression tests..."
    ctest --test-dir "$BUILD_DIR" -C Release --output-on-failure
fi

ARTEFACTS="$BUILD_DIR/LiveCutVariant_artefacts/Release"
[ -d "$ARTEFACTS" ] || ARTEFACTS="$BUILD_DIR/LiveCutVariant_artefacts"
VST3="$ARTEFACTS/VST3/$PRODUCT.vst3"
APP="$ARTEFACTS/Standalone/$PRODUCT"
[ -d "$VST3" ] || { echo "VST3 bundle not found at $VST3"; exit 1; }
[ -f "$APP" ] || { echo "Standalone not found at $APP"; exit 1; }

echo "Packaging $PACKAGE..."
STAGE="$DIST_DIR/$PACKAGE"
rm -rf "$STAGE" "$DIST_DIR/$PACKAGE.tar.gz"
mkdir -p "$STAGE"
cp -a "$VST3" "$STAGE/"
cp -a "$APP" "$STAGE/"
strip --strip-unneeded "$STAGE/$PRODUCT" "$STAGE/$PRODUCT.vst3/Contents/$ARCH-linux/$PRODUCT.so" 2>/dev/null || true
cp "$ROOT_DIR/LICENSE.md" "$STAGE/"
cat > "$STAGE/README-LINUX.txt" <<EOF
LiveCut Ultra $VERSION for Linux ($ARCH) - Xenodimensional Audio
https://xenodimensional.com/livecut-ultra.html

Install the VST3 for your user:
    mkdir -p ~/.vst3/Xenodimensional
    cp -r "LiveCut Ultra.vst3" ~/.vst3/Xenodimensional/
(or system-wide: /usr/lib/vst3/), then rescan plug-ins in your host.

Run the standalone app:
    ./"LiveCut Ultra"

Runtime libraries: ALSA (libasound2), FreeType, fontconfig and X11 (present on desktop distributions).
JACK is used when available. Built on Ubuntu; needs glibc compatible with the build system or newer.

Free software under the GNU GPL v2 or later. Source: https://github.com/Xenodimensional/LiveCut-Ultra
EOF
tar -C "$DIST_DIR" -czf "$DIST_DIR/$PACKAGE.tar.gz" "$PACKAGE"
echo "Package: $DIST_DIR/$PACKAGE.tar.gz"
