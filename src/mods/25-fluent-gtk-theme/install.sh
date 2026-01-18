set -e                  # exit on error
set -o pipefail         # exit on pipeline error
set -u                  # treat unset variable as error

print_ok "Installing Fluent theme from GitHub"
mkdir -p ./themes/
# Download directly from GitHub
wget --timeout=10 --tries=3 https://github.com/vinceliuice/Fluent-gtk-theme/archive/refs/heads/master.zip -O ./themes/fluent-gtk-theme.zip
unzip -q -O UTF-8 ./themes/fluent-gtk-theme.zip -d ./themes/
# Rename to standard name
mv ./themes/Fluent-gtk-theme-master ./themes/fluent-gtk-theme || true
judge "Download Fluent theme"

(
    cd ./themes/fluent-gtk-theme && \
    ./install.sh --tweaks noborder round --theme all 
)
judge "Install Fluent theme"