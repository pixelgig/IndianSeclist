#!/usr/bin/env bash
set -euo pipefail

project_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
output_dir="$project_dir/dist"
upstream_commit=adb2e38941662f105b57134e0155ec468da294ad
work_dir=$(mktemp -d "${TMPDIR:-/tmp}/kali-live-usb.XXXXXXXX")
trap 'rm -rf -- "$work_dir"' EXIT

git clone --quiet --no-checkout https://gitlab.com/kalilinux/build-scripts/kali-live.git "$work_dir"
git -C "$work_dir" checkout --quiet --detach "$upstream_commit"
cp -a "$project_dir/profile/." "$work_dir/kali-config/variant-xfce-light/"

mkdir -p "$output_dir"
cd "$work_dir"
if ! CONTAINER=docker ./build-in-container.sh --variant xfce-light --arch amd64 \
    --branch kali-rolling --mirror https://kali.download/kali --hostname kali-usb; then
    find output -maxdepth 1 -name '*.log' -exec cp -- {} "$output_dir/build.log" \; 2>/dev/null || true
    exit 1
fi

shopt -s nullglob
images=(output/*.iso)
if [ "${#images[@]}" -ne 1 ]; then
    printf 'Expected exactly one ISO, found %s\n' "${#images[@]}" >&2
    exit 1
fi
cp -- "${images[0]}" "$output_dir/kali-live-usb-amd64.iso"
cp -- "${images[0]}.log" "$output_dir/build.log"
cd "$output_dir"
sha256sum kali-live-usb-amd64.iso > SHA256SUMS
