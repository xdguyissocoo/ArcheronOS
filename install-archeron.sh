#!/usr/bin/env bash
# Archeron post-install — for existing Arch Linux systems
# Usage: curl -fsSL https://raw.githubusercontent.com/xdguyissocoo/ArcheronOS/main/install-archeron.sh | sudo bash
set -euo pipefail

LOG="archeron-install.log"
exec > >(tee -a "$LOG") 2>&1

log() { echo "[Archeron] $*"; }
die() { echo "[Archeron] ERROR: $*" >&2; exit 1; }

[[ -f /etc/arch-release ]] || die "Archeron requires Arch Linux."
[[ $EUID -eq 0 ]] || die "Run as root: sudo ./install-archeron.sh"

log "Updating system"
pacman -Syu --noconfirm

# Enable multilib
if ! grep -q "^\[multilib\]" /etc/pacman.conf; then
    log "Enabling multilib"
    cat >> /etc/pacman.conf <<'EOF'

[multilib]
Include = /etc/pacman.d/mirrorlist
EOF
    pacman -Sy --noconfirm
fi

log "Installing base + desktops"
pacman -S --noconfirm --needed \
  base-devel git nano vim wget curl \
  hyprland waybar wofi dunst swaybg swaylock swayidle \
  xfce4 xfce4-goodies gnome gnome-extra plasma plasma-workspace \
  sddm gdm lightdm lightdm-gtk-greeter \
  os-prober grub efibootmgr

log "Installing preinstalled apps"
pacman -S --noconfirm --needed \
  firefox kitty zed vlc wine steam \
  distrobox bottles flatpak \
  python python-pip rustup gcc clang dart

log "Installing cybersecurity tools"
pacman -S --noconfirm --needed \
  aircrack-ng nmap john hashcat wireshark-qt

log "Installing audio/video"
pacman -S --noconfirm --needed \
  pipewire pipewire-pulse pipewire-alsa wireplumber \
  networkmanager bluez bluez-utils

# rustup stable
rustup default stable 2>/dev/null || true

# Custom apps
log "Installing custom apps"
mkdir -p /opt/archeron/apps
curl -fsSL https://raw.githubusercontent.com/xdguyissocoo/ArcheronOS/main/apps/super-package-installer/main.py \
    -o /opt/archeron/apps/super-package-installer.py
curl -fsSL https://raw.githubusercontent.com/xdguyissocoo/ArcheronOS/main/apps/archeron-settings/archeron_settings.py \
    -o /opt/archeron/apps/archeron-settings.py
chmod +x /opt/archeron/apps/*.py

cat > /usr/share/applications/super-package-installer.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Super Package Installer
Exec=python3 /opt/archeron/apps/super-package-installer.py
Icon=utilities-terminal
Categories=System;Settings;
EOF
cat > /usr/share/applications/archeron-settings.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Archeron Settings
Exec=python3 /opt/archeron/apps/archeron-settings.py
Icon=preferences-system
Categories=System;Settings;
EOF

systemctl enable NetworkManager 2>/dev/null || true
systemctl enable bluetooth 2>/dev/null || true
systemctl enable lightdm 2>/dev/null || systemctl enable sddm 2>/dev/null || true

log "Archeron setup complete — reboot to select your desktop"
