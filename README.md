# Archeron

A fast, modern, Arch-based Linux distro. Dark purple glass theme.

## Build (on an Arch Linux host with archiso)

```bash
sudo pacman -S archiso
git clone <this repo>
cd archeron
sudo ./build.sh
```

Output: `out/archeron-*.iso` + `.sha256`.

## Test in QEMU

BIOS:
```bash
qemu-system-x86_64 -m 4096 -cdrom out/archeron-*.iso -boot d
```

UEFI:
```bash
qemu-system-x86_64 -m 4096 -bios /usr/share/ovmf/x64/OVMF.fd -cdrom out/archeron-*.iso -boot d
```

## Flash to USB
```bash
sudo dd if=out/archeron-*.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

## Step-by-step guides
- **Arch host:** `docs/INSTALL_ARCH.md`
- **Debian/Ubuntu host:** `docs/INSTALL_DEBIAN_UBUNTU.md`
- **VM setup (UEFI + BIOS):** `docs/VM_SETUP.md`

## Custom apps
- Super Package Installer: `python3 apps/super-package-installer/main.py`
- Archeron Settings: `python3 apps/archeron-settings/archeron_settings.py`

## Notes
- Multilib enabled for Steam/Wine.
- Calamares built from AUR into local repo (see calamares/).
- Cybersecurity tools optional checkbox in installer.
