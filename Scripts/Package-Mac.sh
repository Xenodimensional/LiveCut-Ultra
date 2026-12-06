#!/bin/bash
# LiveCut Ultra - macOS install archive (the same layout as the Xenodimensional macOS installer kit).
#   Scripts/Package-Mac.sh            package the bundles from the last Scripts/Build-Mac.sh run
# Run Build-Mac.sh first (LIVECUT_UNIVERSAL=1 for a universal release). Writes
#   dist/LiveCut-Ultra-<ver>-macOS.zip  with Files/, READ ME FIRST.txt and Install/Uninstall .command
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PRODUCT="LiveCut Ultra"
ARTEFACTS="$ROOT_DIR/build-mac/LiveCutVariant_artefacts/Release"
KIT="$ROOT_DIR/Packaging/macOS"
DIST_DIR="$ROOT_DIR/dist"
VERSION="$(sed -n 's/^project(LiveCutVariant VERSION \([0-9.]*\).*/\1/p' "$ROOT_DIR/CMakeLists.txt")"
[ -n "$VERSION" ] || { echo "Could not read the version from CMakeLists.txt"; exit 1; }
PACKAGE="LiveCut-Ultra-$VERSION-macOS"
STAGE="$DIST_DIR/$PACKAGE"

[ "$(uname -s)" = "Darwin" ] || { echo "Run this on macOS (ditto, codesign)."; exit 1; }
for b in "VST3/$PRODUCT.vst3" "AU/$PRODUCT.component" "Standalone/$PRODUCT.app"; do
    [ -d "$ARTEFACTS/$b" ] || { echo "Missing $ARTEFACTS/$b - run Scripts/Build-Mac.sh first."; exit 1; }
    /usr/bin/codesign --verify --deep --strict "$ARTEFACTS/$b" || { echo "Signature check failed: $b"; exit 1; }
done

echo "Packaging $PACKAGE..."
rm -rf "$STAGE" "$DIST_DIR/$PACKAGE.zip"
mkdir -p "$STAGE/Files/Plug-Ins/VST3" "$STAGE/Files/Plug-Ins/Components" "$STAGE/Files/Applications"
/usr/bin/ditto "$ARTEFACTS/VST3/$PRODUCT.vst3" "$STAGE/Files/Plug-Ins/VST3/$PRODUCT.vst3"
/usr/bin/ditto "$ARTEFACTS/AU/$PRODUCT.component" "$STAGE/Files/Plug-Ins/Components/$PRODUCT.component"
/usr/bin/ditto "$ARTEFACTS/Standalone/$PRODUCT.app" "$STAGE/Files/Applications/$PRODUCT.app"
find "$STAGE" \( -name '.DS_Store' -o -name 'desktop.ini' \) -delete

# Kit files carry @VERSION@; the README's underline is resized to its title line.
for f in "READ ME FIRST.txt" "Install $PRODUCT.command" "Uninstall $PRODUCT.command"; do
    sed "s/@VERSION@/$VERSION/g" "$KIT/$f" > "$STAGE/$f"
done
TITLE="$(head -n 1 "$STAGE/READ ME FIRST.txt")"
UNDERLINE="$(printf '%*s' "${#TITLE}" '' | tr ' ' '=')"
sed -i '' "2s/.*/$UNDERLINE/" "$STAGE/READ ME FIRST.txt"
chmod 755 "$STAGE/Install $PRODUCT.command" "$STAGE/Uninstall $PRODUCT.command"
chmod 644 "$STAGE/READ ME FIRST.txt"

# ditto keeps the Unix permissions and bundle structure; --norsrc avoids __MACOSX entries.
( cd "$DIST_DIR" && /usr/bin/ditto -c -k --norsrc --keepParent "$PACKAGE" "$PACKAGE.zip" )
echo "Package: $DIST_DIR/$PACKAGE.zip"
