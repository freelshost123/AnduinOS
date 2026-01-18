set -e                  # exit on error
set -o pipefail         # exit on pipeline error
set -u                  # treat unset variable as error

print_ok "Enabling gnome extensions for root..."

# Find gext in PATH or use pipx run as fallback
GEXT_CMD="gext"
if ! command -v gext &> /dev/null; then
    if [ -f "/root/.local/bin/gext" ]; then
        GEXT_CMD="/root/.local/bin/gext"
    else
        GEXT_CMD="pipx run gnome-extensions-cli"
    fi
fi

# Enable extensions with error handling
enable_extension() {
    local ext_id="$1"
    print_info "Enabling $ext_id..."
    $GEXT_CMD -F enable "$ext_id" || print_warn "Failed to enable $ext_id, continuing..."
}

enable_extension "arcmenu@arcmenu.com"
enable_extension "blur-my-shell@aunetx"
enable_extension "ProxySwitcher@flannaghan.com"
enable_extension "customize-ibus@hollowman.ml"
enable_extension "dash-to-panel@jderose9.github.com"
enable_extension "network-stats@gnome.noroadsleft.xyz"
enable_extension "simple-weather@romanlefler.com"
enable_extension "switcher@anduinos"
enable_extension "noti-bottom-right@anduinos"
enable_extension "loc@anduinos.com"
enable_extension "lockkeys@vaina.lt"
enable_extension "tiling-assistant@leleat-on-github"
enable_extension "mediacontrols@cliffniff.github.com"
enable_extension "clipboard-indicator@tudmotu.com"

judge "Enable gnome extensions"

# Install jq:
print_ok "Updating gnome extensions to force enable for gnome 49..."
apt install $INTERACTIVE jq --no-install-recommends
find /usr/share/gnome-shell/extensions -type f -name metadata.json | while IFS= read -r file; do
    if jq -e 'has("shell-version")' "$file" > /dev/null; then
        if jq -e '.["shell-version"] | index("49")' "$file" > /dev/null; then
            print_info "$file already supports gnome \"49\"."
        else
            print_warn "$file does not contain \"49\", updating file..."
            tmpfile=$(mktemp)
            jq '.["shell-version"] += ["49"]' "$file" > "$tmpfile" && mv "$tmpfile" "$file"
            chmod 644 "$file"
        fi
    else
        print_warn "$file does not contain \"shell-version\", skipping..."
    fi
done