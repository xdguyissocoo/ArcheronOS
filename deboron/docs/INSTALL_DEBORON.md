# Deboron — Step-by-Step Install Guide

**Deboron** is the Debian-based sibling of Archeron. It installs the same dark purple glass desktop, apps, and cybersecurity tools on top of Debian, Ubuntu, or Kali using `apt`.

## Supported distros
- Debian 12+
- Ubuntu 22.04+
- Kali (Debian-based)

## 1. Download the installer

From your base distro:

```bash
curl -fsSL https://raw.githubusercontent.com/xdguyissocoo/ArcheronOS/main/install-deboron.sh \
    -o install-deboron.sh
chmod +x install-deboron.sh
```

Or one-liner:

```bash
curl -fsSL https://raw.githubusercontent.com/xdguyissocoo/ArcheronOS/main/install-deboron.sh | sudo bash
```

## 2. Run the installer

```bash
sudo ./install-deboron.sh
```

What it does:
1. Updates the system (`apt update && apt upgrade`)
2. Enables `i386` architecture (Steam/Wine multilib equivalent)
3. Installs core packages: pipewire, NetworkManager, GRUB, efibootmgr, ntfs-3g, flatpak, xdg-utils
4. Installs desktop environments: XFCE, GNOME, KDE Plasma, Hyprland (via Flatpak if needed)
5. Installs LightDM/SDDM/GDM
6. Installs apps: firefox, kitty, zed, git, python, gcc, rustup, dart, wine, steam, vlc, bottles, distrobox
7. Installs cybersecurity tools: aircrack-ng, nmap, john, hashcat, wireshark-qt
8. Installs custom apps: Super Package Installer, Archeron Settings
9. Enables NetworkManager, bluetooth, display manager

## 3. Reboot and pick your desktop

```bash
sudo reboot
```

At the login screen, choose: **Hyprland**, **XFCE**, **GNOME**, or **KDE Plasma**.

## 4. Finish setup

- Launch **Archeron Settings** → Mode (Normal/Gaming/Graphics), Appearance, Default apps.
- Launch **Super Package Installer** → browse categories → install with one click (shows exact command, copyable, runnable in terminal).
- Cybersecurity tools are preinstalled; toggle them in the installer's optional page if needed.

## 5. Optional: add a second OS for dual boot

GRUB + os-prober are installed. Run:

```bash
sudo update-grub
```

## Troubleshooting

- `dart not in repos`: install via Snap (`snap install dart`) or the Dart SDK tarball.
- `Steam won't launch`: ensure i386 arch is enabled (`dpkg --add-architecture i386`) and reboot.
- `Hyprland not found`: it installs via Flatpak; launch with `flatpak run org.hyprpower.hyprland`.
- `Wine needs multilib`: Wine 64 + 32-bit packages are pulled via i386 arch.
