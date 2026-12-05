#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
PRODUCT="LiveCut Ultra"
ARTIFACTS="$ROOT/build-mac/LiveCutVariant_artefacts/Release"
VST3="$ARTIFACTS/VST3/$PRODUCT.vst3"
AU="$ARTIFACTS/AU/$PRODUCT.component"
if [ ! -d "$VST3" ] || [ ! -d "$AU" ]; then
    echo "LiveCut Ultra Release bundles not found; run BUILD_MAC.command or BUILD_MAC_UNIVERSAL.command first."
    if [ -t 0 ]; then read -r -p "Press Return to close..." _; fi
    exit 1
fi
DEST_VST3="$HOME/Library/Audio/Plug-Ins/VST3/Xenodimensional/$PRODUCT"
DEST_AU="$HOME/Library/Audio/Plug-Ins/Components"
mkdir -p "$DEST_VST3" "$DEST_AU"
/usr/bin/codesign --force --deep --sign - --timestamp=none "$VST3"
/usr/bin/codesign --force --deep --sign - --timestamp=none "$AU"
rm -rf "$DEST_VST3/$PRODUCT.vst3" "$DEST_AU/$PRODUCT.component"
/usr/bin/ditto "$VST3" "$DEST_VST3/$PRODUCT.vst3"
/usr/bin/ditto "$AU" "$DEST_AU/$PRODUCT.component"
echo "Installed: $DEST_VST3/$PRODUCT.vst3"
echo "Installed: $DEST_AU/$PRODUCT.component"
echo "Restart or rescan plug-ins in your host (Xenodimensional > LiveCut Ultra)."
if [ -t 0 ]; then read -r -p "Press Return to close..." _; fi
