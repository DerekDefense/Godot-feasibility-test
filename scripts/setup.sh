#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
SECONDS=0
mkdir -p .tools/debs .tools/sys out
archive=Godot_v4.6.3-stable_linux.x86_64.zip
base=https://github.com/godotengine/godot-builds/releases/download/4.6.3-stable
fetch() {
    local url=$1 dest=$2
    if [[ ! -s $dest ]]; then
        curl -fsSL --retry 2 --max-time 160 "$url" -o "$dest.part"
        mv "$dest.part" "$dest"
    fi
}
fetch "$base/$archive" ".tools/$archive"
echo "a035258da32b77f966a5376f9fa29c30a6adde826a85ba918e1605bd1fc9823eba7d85f1dd5e748956bd2ba72827c0025ffa11bb82aec91128c407a2e723c99c  .tools/$archive" | sha512sum -c
unzip -oq ".tools/$archive" -d .tools
install_deb() {
    local path=$1 hash=$2 dest=".tools/debs/${1##*/}"
    fetch "https://deb.debian.org/debian/pool/main/$path" "$dest"
    echo "$hash  $dest" | sha256sum -c
    dpkg-deb -x "$dest" .tools/sys
}
install_deb x/xorg-server/xvfb_21.1.16-1.3+deb13u4_amd64.deb 893d87bf159b6de077a929fc796a73c39f837d45310b2076e3eeebebb80552b6
install_deb x/xdotool/libxdo3_3.20160805.1-5.1_amd64.deb d634e25d2b50af140ee9f44bab507fcfb665f3556fd483faefdb56e85598cc12
install_deb x/xdotool/xdotool_3.20160805.1-5.1_amd64.deb 98ac8681533b01020c7288fb2e9de403d586747dab48cfd58e04cb00d0c44fb1
install_deb m/mesa-demos/mesa-utils-bin_9.0.0-2+b2_amd64.deb 26ab6bf7ff781cb903a6b1b3518a1926a799024289853cc3693ee0dd922e1e13
python3 -c 'import PIL; print("Pillow", PIL.__version__)'
printf 'Setup duration: %s s (download cache may be warm)\n' "$SECONDS"
