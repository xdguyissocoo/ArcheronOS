# ArcheronOS

A fast, modern, dark purple glass Linux distro — **two variants**:

- **Archeron** — Arch-based (ISO via archiso, pacman, AUR).
- **Deboron** — Debian-based (installs on top of Debian / Ubuntu / Kali via apt).

Both ship the same custom apps, desktop choices (Hyprland, XFCE, GNOME, KDE Plasma), and cybersecurity toolset.

## Quick install (post-install on an existing system)

### Archeron (Arch Linux)
```bash
curl -fsSL https://raw.githubusercontent.com/xdguyissocoo/ArcheronOS/main/install-archeron.sh | sudo bash
```

### Deboron (Debian / Ubuntu / Kali)
```bash
curl -fsSL https://raw.githubusercontent.com/xdguyissocoo/ArcheronOS/main/install-deboron.sh | sudo bash
```

## Build the Archeron ISO (Arch host)
```bash
sudo pacman -S archiso arch-install-scripts git base-devel
git clone https://github.com/xdguyissocoo/ArcheronOS.git
cd ArcheronOS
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
- **Archeron build (Arch host):** `archeron/docs/INSTALL_ARCH.md`
- **Archeron on Debian/Ubuntu host:** `archeron/docs/INSTALL_DEBIAN_UBUNTU.md`
- **Deboron (Debian/Ubuntu/Kali):** `deboron/docs/INSTALL_DEBORON.md`
- **VM setup (UEFI + BIOS):** `archeron/docs/VM_SETUP.md`

## Custom apps
- Super Package Installer: `python3 apps/super-package-installer/main.py`
- Archeron Settings: `python3 apps/archeron-settings/archeron_settings.py`

## Notes
- Multilib enabled for Steam/Wine.
- Calamares built from AUR into local repo (see calamares/).
- Cybersecurity tools optional checkbox in installer.
- Both installers are available as release assets: `install-archeron.sh`, `install-deboron.sh`.
