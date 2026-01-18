set -e                  # exit on error
set -o pipefail         # exit on pipeline error
set -u                  # treat unset variable as error

print_ok "Patching Arc Menu..."

ARCMENU_DIR="/usr/share/gnome-shell/extensions/arcmenu@arcmenu.com"

# Check if ArcMenu is installed at system level, if not check user level
if [ ! -d "$ARCMENU_DIR" ]; then
    ARCMENU_DIR="/root/.local/share/gnome-shell/extensions/arcmenu@arcmenu.com"
    if [ ! -d "$ARCMENU_DIR" ]; then
        print_warn "ArcMenu not found, skipping patch..."
        exit 0
    fi
fi

print_ok "Patch Arc Menu logo..."
mkdir -p "$ARCMENU_DIR/icons/"
if [ -f ./logo.svg ]; then
    cp ./logo.svg "$ARCMENU_DIR/icons/anduinos-logo.svg"
    judge "Patch Arc Menu logo"
else
    print_warn "Logo not found, skipping..."
fi

print_ok "Patch Arc Menu text..."
if [ -f "$ARCMENU_DIR/appMenu.js" ]; then
    sed -i 's/Unpin from ArcMenu/Unpin from Start menu/g' "$ARCMENU_DIR/appMenu.js"
    sed -i 's/Pin to ArcMenu/Pin to Start menu/g' "$ARCMENU_DIR/appMenu.js"
    judge "Patch Arc Menu text"
else
    print_warn "appMenu.js not found, skipping text patch..."
fi

print_ok "Patch Arc Menu localization..."
# TODO: Localization for other languages
if [ -f "$ARCMENU_DIR/locale/zh_CN/LC_MESSAGES/arcmenu.mo" ]; then
    msgunfmt "$ARCMENU_DIR/locale/zh_CN/LC_MESSAGES/arcmenu.mo" -o /tmp/arcmenu.po
    cat << EOF >> /tmp/arcmenu.po
msgid "Pin to Start menu"
msgstr "固定到开始菜单"

msgid "Unpin from Start menu"
msgstr "从开始菜单取消固定"

EOF
    msgfmt /tmp/arcmenu.po -o "$ARCMENU_DIR/locale/zh_CN/LC_MESSAGES/arcmenu.mo"
    judge "Patch Arc Menu localization"
    rm /tmp/arcmenu.po
else
    print_warn "Chinese localization not found, skipping..."
fi