#!/usr/bin/env bash
set -euo pipefail
project_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
cd "$project_dir/dist"
sha256sum --check SHA256SUMS

work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
iso=kali-live-usb-amd64.iso
xorriso -osirrox on -indev "$iso" -extract /live/filesystem.squashfs "$work_dir/live.squashfs"
xorriso -indev "$iso" -report_el_torito plain > "$work_dir/boot.txt"
grep -q 'El Torito boot img' "$work_dir/boot.txt"

unsquashfs -cat "$work_dir/live.squashfs" var/lib/dpkg/status |
    awk '/^Package: / {package=$2} /^Status: install ok installed$/ {print package}' |
    sort -u > packages.txt
while IFS= read -r package; do
    grep -Fxq -- "$package" packages.txt || {
        printf 'Missing package: %s\n' "$package" >&2
        exit 1
    }
done < "$project_dir/profile/package-lists/audit.list.chroot"
for package in kali-linux-core kali-desktop-xfce kali-desktop-live \
    linux-headers-amd64 kali-linux-firmware firmware-atheros firmware-ath9k-htc \
    firmware-iwlwifi firmware-mediatek firmware-realtek; do
    grep -Fxq -- "$package" packages.txt || {
        printf 'Missing base or hardware package: %s\n' "$package" >&2
        exit 1
    }
done
if grep -Ex 'kali-linux-default|kali-tools-wireless|kali-tools-passwords|hcxdumptool|wireshark|wireshark-qt|tshark' packages.txt; then
    printf 'Unexpected package in live image\n' >&2
    exit 1
fi
unsquashfs -ll "$work_dir/live.squashfs" usr/share/wordlists/rockyou.txt usr/local/bin/kali-usb-check > "$work_dir/files.txt"
grep -q '/usr/share/wordlists/rockyou.txt$' "$work_dir/files.txt"
grep -q '/usr/local/bin/kali-usb-check$' "$work_dir/files.txt"
unsquashfs -cat "$work_dir/live.squashfs" etc/systemd/zram-generator.conf > "$work_dir/zram.conf"
cmp "$project_dir/profile/includes.chroot/etc/systemd/zram-generator.conf" "$work_dir/zram.conf"
