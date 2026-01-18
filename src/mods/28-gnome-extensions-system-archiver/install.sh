set -e                  # exit on error
set -o pipefail         # exit on pipeline error
set -u                  # treat unset variable as error

print_ok "Archiving GNOME extensions to system level"

# Check if source directory exists and has content
if [ -d "/root/.local/share/gnome-shell/extensions" ] && [ "$(ls -A /root/.local/share/gnome-shell/extensions)" ]; then
    mkdir -p /usr/share/gnome-shell/extensions/
    mv /root/.local/share/gnome-shell/extensions/* /usr/share/gnome-shell/extensions/
    judge "Archive GNOME extensions"
else
    print_warn "No extensions found to archive, skipping..."
fi