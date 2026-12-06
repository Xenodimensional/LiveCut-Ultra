#!/bin/bash
# Xenodimensional Audio - LiveCut Ultra @VERSION@ macOS installer
#
# Installs everything in the Files folder beside this script:
#   VST3   -> ~/Library/Audio/Plug-Ins/VST3/Xenodimensional/LiveCut Ultra/
#   AU     -> ~/Library/Audio/Plug-Ins/Components/
#   App    -> /Applications/Xenodimensional Audio/   (or ~/Applications if /Applications is not writable)
#   Extras -> ~/Documents/Xenodimensional Audio/     (manuals, samples, impulse responses)
# Then removes the macOS download quarantine and re-signs each bundle (ad-hoc) so macOS
# loads it without the "cannot be opened" / "is damaged" warning. No password is needed
# unless an old system-wide copy is found and you choose to remove it.

PRODUCT="LiveCut Ultra"
VERSION="@VERSION@"

HERE="$(cd "$(dirname "$0")" && pwd)"
FILES="$HERE/Files"
VST3_DIR="$HOME/Library/Audio/Plug-Ins/VST3/Xenodimensional/$PRODUCT"
AU_DIR="$HOME/Library/Audio/Plug-Ins/Components"
APP_DIR="/Applications/Xenodimensional Audio"
DOCS_DIR="$HOME/Documents"

ok()   { printf '  \033[32mOK\033[0m   %s\n' "$1"; }
warn() { printf '  \033[33m!!\033[0m   %s\n' "$1"; }
fail() { printf '  \033[31mFAIL\033[0m %s\n' "$1"; FAILED=1; }
FAILED=0

finish() {
    echo
    if [ "$FAILED" = "0" ]; then
        echo "$PRODUCT $VERSION is installed. Restart (or rescan plug-ins in) your DAW."
    else
        echo "Some steps failed - see the messages above and the READ ME FIRST file."
    fi
    echo
    read -r -p "Press Return to close this window. " _
    exit "$FAILED"
}

# Make a copied bundle loadable: clear quarantine, restore permissions, ad-hoc sign.
prepare_bundle() {
    local b="$1"
    xattr -cr "$b" 2>/dev/null
    find "$b" -name 'desktop.ini' -delete 2>/dev/null
    find "$b" -name '.DS_Store' -delete 2>/dev/null
    chmod -R u+rwX,go+rX "$b"
    chmod +x "$b/Contents/MacOS/"* 2>/dev/null
    if codesign --force --deep --sign - "$b" >/dev/null 2>&1 && codesign --verify --deep "$b" >/dev/null 2>&1; then
        ok "Prepared and signed $(basename "$b")"
    else
        warn "Could not re-sign $(basename "$b"); it may still load. See READ ME FIRST if your DAW rejects it."
    fi
}

# Copy a bundle into place, replacing any existing copy.
install_bundle() {
    local src="$1" destdir="$2"
    local dest="$destdir/$(basename "$src")"
    mkdir -p "$destdir" || { fail "Could not create $destdir"; return 1; }
    rm -rf "$dest"
    if ditto "$src" "$dest"; then
        ok "Installed $dest"
        prepare_bundle "$dest"
    else
        fail "Could not copy $(basename "$src") to $destdir"
    fi
}

clear
echo "=============================================================="
echo "  Xenodimensional Audio - $PRODUCT $VERSION installer"
echo "=============================================================="
echo

if [ ! -d "$FILES" ]; then
    fail "The Files folder is missing. Unzip the whole archive and run this script from inside it."
    finish
fi

# --- Remove stale copies from earlier manual installs -------------------------------------------
echo "Checking for older copies..."
for old in "$HOME/Library/Audio/Plug-Ins/VST3/$PRODUCT.vst3" "/Applications/$PRODUCT.app"; do
    if [ -e "$old" ]; then
        rm -rf "$old" 2>/dev/null && ok "Removed older copy $old" || warn "Could not remove $old (remove it by hand)"
    fi
done
SYSTEM_OLD=()
for old in "/Library/Audio/Plug-Ins/VST3/$PRODUCT.vst3" \
           "/Library/Audio/Plug-Ins/VST3/Xenodimensional/$PRODUCT" \
           "/Library/Audio/Plug-Ins/Components/$PRODUCT.component"; do
    [ -e "$old" ] && SYSTEM_OLD+=("$old")
done
if [ ${#SYSTEM_OLD[@]} -gt 0 ]; then
    echo
    echo "  Older system-wide copies were found. Your DAW would see $PRODUCT twice:"
    for old in "${SYSTEM_OLD[@]}"; do echo "    $old"; done
    read -r -p "  Remove them now? Your Mac login password will be asked for. [Y/n] " answer
    if [[ ! "$answer" =~ ^[Nn] ]]; then
        if sudo rm -rf "${SYSTEM_OLD[@]}"; then ok "Removed older system-wide copies"; else warn "Older copies were not removed"; fi
    else
        warn "Left the older system-wide copies in place"
    fi
fi
echo

# --- Plug-ins -----------------------------------------------------------------------------------
echo "Installing plug-ins..."
for b in "$FILES/Plug-Ins/VST3/"*.vst3; do [ -d "$b" ] && install_bundle "$b" "$VST3_DIR"; done
for b in "$FILES/Plug-Ins/Components/"*.component; do [ -d "$b" ] && install_bundle "$b" "$AU_DIR"; done
echo

# --- Standalone application ---------------------------------------------------------------------
if ls "$FILES/Applications/"*.app >/dev/null 2>&1; then
    echo "Installing the standalone application..."
    if ! mkdir -p "$APP_DIR" 2>/dev/null || [ ! -w "$APP_DIR" ]; then
        APP_DIR="$HOME/Applications/Xenodimensional Audio"
        warn "/Applications is not writable for this account; using $APP_DIR"
    fi
    for b in "$FILES/Applications/"*.app; do install_bundle "$b" "$APP_DIR"; done
    echo
fi

# --- Documents content (manuals, factory samples, impulse responses) ---------------------------
if [ -d "$FILES/Documents" ]; then
    echo "Copying manuals and content to your Documents folder..."
    echo "  (If macOS asks whether Terminal may access Documents, click OK.)"
    if ditto "$FILES/Documents" "$DOCS_DIR"; then
        xattr -cr "$DOCS_DIR/Xenodimensional Audio" 2>/dev/null
        ( cd "$FILES/Documents" && find . -mindepth 2 -maxdepth 2 -print ) | sed 's|^\./|    ~/Documents/|' | sort -u | while read -r line; do echo "$line"; done
        ok "Content copied"
    else
        fail "Could not copy content into $DOCS_DIR"
    fi
    echo
fi

# Make Logic / GarageBand notice the new Audio Unit without a restart.
killall -9 AudioComponentRegistrar >/dev/null 2>&1

finish
