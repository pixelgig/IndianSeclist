# Kali XFCE Live USB

This project builds a 64-bit Kali rolling Live ISO using Kali's upstream XFCE Light profile. It is intended for standard USB persistence, optional internet through NetworkManager, passive Wi-Fi inspection, and local password verification from existing files. Kali's standard firmware bundle is included. Both physical adapters still need a boot test.

## Build

Commit this project's contents, including its hidden `.github` directory, to a GitHub repository. Under Actions, run **Build Kali Live USB ISO**. On success, download and unpack the **kali-live-usb-amd64** artifact. It contains the ISO, SHA-256 checksum, and installed package list.

Alternatively, on a Debian-family host with rootful Docker access and space for a full live-build tree, run `./build.sh`. With `xorriso` and `squashfs-tools` installed, run `./verify-image.sh` to inspect the output in `dist/`. The recipe pins Kali's build configuration revision and uses the current rolling package repository.

## Boot and enable standard persistence

Verify the downloaded ISO with `sha256sum -c SHA256SUMS` on Linux. Write the ISO to the intended USB drive in raw image mode. Imaging erases that drive. Follow Kali's official instructions to create an ext4 partition labeled `persistence` in the USB's remaining space and add a `persistence.conf` containing `/ union`. Then select **Live system with USB persistence** from the boot menu. The partition is unencrypted.

[Kali's official guide to Live USB persistence](https://www.kali.org/docs/usb/usb-persistence/)

## First boot checks

Open the bundled guide at `/usr/local/share/kali-usb/quick-start.txt`. Run `kali-usb-check` while offline, with both adapters connected. Pass the mounted HDD path as an optional argument to check writing to that drive. Check that Kismet can use the passive adapter while the other is connected normally. Go online, install a small package through APT, reboot into persistence, and confirm the package is still installed.
