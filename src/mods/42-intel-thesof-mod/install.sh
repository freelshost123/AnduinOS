set -e                  # exit on error
set -o pipefail         # exit on pipeline error
set -u                  # treat unset variable as error

# Use original upstream sources instead of aiursoft mirrors
# SOF binary from official SOF project release
SOF_BIN_LINK="https://github.com/thesofproject/sof-bin/releases/download/v2025.12/sof-bin-2025.12.tar.gz"
# ALSA UCM configuration from official alsa-project repository
ALSA_UCM_CONF_LINK="https://github.com/alsa-project/alsa-ucm-conf/archive/refs/heads/master.zip"

(
    print_ok "Installing Intel SOF Mod"
    tempdir=$(mktemp -d)

    print_ok "Preparing installation directory $tempdir"
    cd "$tempdir" || exit 1

    print_ok "Downloading SOF binaries from official source"
    if ! wget --timeout=10 --tries=3 "$SOF_BIN_LINK" -O sof-bin.tar.gz; then
        print_error "Failed to download SOF binaries"
        exit 1
    fi
    judge "Downloaded SOF binaries"

    print_ok "Extracting SOF binaries"
    tar -xzf sof-bin.tar.gz
    judge "Extracted SOF binaries"

    print_ok "Removing old SOF binaries"
    rm -rf /lib/firmware/intel/sof*
    rm -rf /usr/local/bin/sof-*
    judge "Removed old SOF binaries"

    print_ok "Installing SOF binaries"
    cd ./sof-bin-2025.12
    ./install.sh
    judge "Installed SOF binaries"
    cd ..

    print_ok "Downloading alsa-ucm-conf from official source"
    if ! wget --timeout=10 --tries=3 "$ALSA_UCM_CONF_LINK" -O ./alsa-ucm-conf.zip; then
        print_warn "Failed to download ALSA UCM configuration, continuing with existing..."
    else
        print_ok "Unzipping alsa-ucm-conf"
        mkdir -p ./alsa-ucm/
        unzip -q -O UTF-8 ./alsa-ucm-conf.zip -d ./alsa-ucm/
        judge "Unzip alsa-ucm-conf"

        print_ok "Copying alsa-ucm-conf to /usr/share/alsa/ucm2/"
        # Handle both possible directory names (master or main branch)
        if [ -d "./alsa-ucm/alsa-ucm-conf-master/ucm2/" ]; then
            rsync -Aax --update --delete ./alsa-ucm/alsa-ucm-conf-master/ucm2/ /usr/share/alsa/ucm2/
        elif [ -d "./alsa-ucm/alsa-ucm-conf-main/ucm2/" ]; then
            rsync -Aax --update --delete ./alsa-ucm/alsa-ucm-conf-main/ucm2/ /usr/share/alsa/ucm2/
        else
            print_warn "Could not find ALSA UCM configuration directory"
        fi
        judge "Copy alsa-ucm-conf to /usr/share/alsa/ucm2/"

        print_ok "Cleaning up alsa-ucm-conf"
    fi
    cd ..
    rm -rf ./alsa-ucm/
    rm -rf ./alsa-ucm-conf.zip
    rm -rf "$tempdir"
    judge "Clean up alsa-ucm-conf"
)