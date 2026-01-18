set -e                  # exit on error
set -o pipefail         # exit on pipeline error
set -u                  # treat unset variable as error

print_ok "Patching Dash-to-panel"

DASH_DIR="/usr/share/gnome-shell/extensions/dash-to-panel@jderose9.github.com"

# Check if extension is installed at system level, if not check user level
if [ ! -d "$DASH_DIR" ]; then
    DASH_DIR="/root/.local/share/gnome-shell/extensions/dash-to-panel@jderose9.github.com"
    if [ ! -d "$DASH_DIR" ]; then
        print_warn "Dash-to-panel not found, skipping patch..."
        exit 0
    fi
fi

# Only patch if Chinese locale file exists
if [ -f "$DASH_DIR/locale/zh_CN/LC_MESSAGES/dash-to-panel.mo" ]; then
    msgunfmt "$DASH_DIR/locale/zh_CN/LC_MESSAGES/dash-to-panel.mo" -o /tmp/dash-to-panel.po
    sed -i "s/Dash to Panel 设置/任务栏设置/g" /tmp/dash-to-panel.po
    msgfmt /tmp/dash-to-panel.po -o "$DASH_DIR/locale/zh_CN/LC_MESSAGES/dash-to-panel.mo"
    judge "Patch Dash-to-panel"
    rm /tmp/dash-to-panel.po
else
    print_warn "Chinese localization not found for Dash-to-panel, skipping..."
fi