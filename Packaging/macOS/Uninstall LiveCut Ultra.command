#!/bin/bash
# Xenodimensional Audio - LiveCut Ultra macOS uninstaller
# Removes the plug-ins and the standalone app. Your presets, manuals and other files in
# ~/Documents/Xenodimensional Audio are left alone (delete them by hand if you want them gone).

PRODUCT="LiveCut Ultra"

clear
echo "=============================================================="
echo "  Xenodimensional Audio - uninstall $PRODUCT"
echo "=============================================================="
echo
read -r -p "Remove $PRODUCT from this Mac? [y/N] " answer
if [[ ! "$answer" =~ ^[Yy] ]]; then echo "Nothing was removed."; read -r -p "Press Return to close. " _; exit 0; fi
echo

for item in "$HOME/Library/Audio/Plug-Ins/VST3/Xenodimensional/$PRODUCT" \
            "$HOME/Library/Audio/Plug-Ins/VST3/$PRODUCT.vst3" \
            "$HOME/Library/Audio/Plug-Ins/Components/$PRODUCT.component" \
            "/Applications/Xenodimensional Audio/$PRODUCT.app" \
            "$HOME/Applications/Xenodimensional Audio/$PRODUCT.app" \
            "/Applications/$PRODUCT.app"; do
    if [ -e "$item" ]; then
        rm -rf "$item" && echo "  Removed $item" || echo "  Could not remove $item"
    fi
done
# Tidy up empty parent folders.
rmdir "$HOME/Library/Audio/Plug-Ins/VST3/Xenodimensional" 2>/dev/null
rmdir "/Applications/Xenodimensional Audio" 2>/dev/null
rmdir "$HOME/Applications/Xenodimensional Audio" 2>/dev/null
killall -9 AudioComponentRegistrar >/dev/null 2>&1

echo
echo "$PRODUCT has been removed. Your files in ~/Documents/Xenodimensional Audio were kept."
read -r -p "Press Return to close this window. " _
