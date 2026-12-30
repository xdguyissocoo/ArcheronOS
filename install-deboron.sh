#!/usr/bin/env bash
# Deboron installer — for Debian / Ubuntu / Kali
# Usage: curl -fsSL https://raw.githubusercontent.com/xdguyissocoo/ArcheronOS/main/install-deboron.sh | sudo bash
# Requires: root, Debian 12+, Ubuntu 22.04+, or Kali (Debian base).
set -euo pipefail

LOG="deboron-install.log"
exec > >(tee -a "$LOG") 2>&1

log() { echo "[Deboron] $*"; }
die() { echo "[Deboron] ERROR: $*" >&2; exit 1; }

log "Detecting OS"
if [[ -f /etc/debian_version ]]; then
    DISTRO=debian
elif [[ -f /etc/arch-release ]]; then
    DISTRO=arch
else
    die "Deboron requires Debian/Ubuntu/Kali (Debian-based). Your system: $DISTRO"
fi
log "Detected: $DISTRO"

if [[ $EUID -ne 0 ]]; then
    die "Run as root: sudo ./install-deboron.sh"
fi

# Select base package manager
PKG="apt"
APT_OPTS=(apt-get -y -o Dpkg::Options::="--force-confold")

log "Updating system"
$PKG update
$PKG upgrade -y

# Enable i386 (Steam/Wine multilib equivalent)
log "Enabling i386 architecture"
$PKG install -y software-properties-common
dpkg --add-architecture i386

# Core
log "Installing core packages"
$PKG install -y curl wget git nano vim sudo build-essential \
    python3 python3-pip python3-gi python3-gobject gtk4 libadwaita-1 \
    pipewire pipewire-pulse wireplumber network-manager \
    os-prober grub2 efibootmgr dosfstools ntfs-3g exfatprogs \
    btrfs-progs xfsprogs e2fsprogs flatpak xdg-utils xdg-user-dirs

# Desktop environments (all available; user picks one)
log "Installing desktop environments (hyprland, xfce4, gnome, kde)"
$PKG install -y xfce4 xfce4-goodies
$PKG install -y gnome gnome-extra
$PKG install -y plasma-desktop plasma-workspace
# Hyprland (from Debian repos where available, else Flatpak)
if ! command -v Hyprland >/dev/null 2>&1; then
    log "Hyprland not in repos — installing via Flatpak"
    $PKG install -y flatpak
    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    flatpak install -y flathub org.hyprpower.hyprland 2>/dev/null || true
fi
$PKG install -y lightdm lightdm-gtk-greeter
$PKG install -y sddm 2>/dev/null || true

# Preinstalled apps
log "Installing preinstalled apps"
$PKG install -y firefox kitty zed git python3 gcc rustc cargo vlc wine64 wine32 2>/dev/null || \
    $PKG install -y firefox kitty zed git python3 gcc rustc cargo vlc wine
# dart (snap or appimage)
$PKG install -y dart 2>/dev/null || log "dart not in repos — install via snap or SDK"
# Bottles, Distrobox, Steam
$PKG install -y distrobox 2>/dev/null || true
$PKG install -y bottles 2>/dev/null || true
# Steam (multilib via i386)
$PKG install -y steam 2>/dev/null || $PKG install -y steam-installer 2>/dev/null || log "Steam install failed — enable i386 and retry"

# Cybersecurity tools (checkbox; included by default)
log "Installing cybersecurity tools"
$PKG install -y aircrack-ng nmap john hashcat wireshark-qt

# Rust toolchain stable
log "Installing rustup"
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
source "$HOME/.cargo/env" 2>/dev/null || true
rustup default stable 2>/dev/null || true

# Custom Python+GTK4 apps
log "Installing custom apps"
# Super Package Installer
mkdir -p /opt/deboron/apps
curl -fsSL https://raw.githubusercontent.com/xdguyissocoo/ArcheronOS/main/apps/super-package-installer/main.py \
    -o /opt/deboron/apps/super-package-installer.py
# Archeron Settings
curl -fsSL https://raw.githubusercontent.com/xdguyissocoo/ArcheronOS/main/apps/archeron-settings/archeron_settings.py \
    -o /opt/deboron/apps/archeron-settings.py
chmod +x /opt/deboron/apps/*.py

# Desktop entries
cat > /usr/share/applications/super-package-installer.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Super Package Installer
Exec=python3 /opt/deboron/apps/super-package-installer.py
Icon=utilities-terminal
Categories=System;Settings;
EOF
cat > /usr/share/applications/archeron-settings.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Archeron Settings
Exec=python3 /opt/deboron/apps/archeron-settings.py
Icon=preferences-system
Categories=System;Settings;
EOF

# Display manager enable
log "Enabling display manager"
systemctl enable lightdm 2>/dev/null || systemctl enable sddm 2>/dev/null || true
systemctl enable NetworkManager 2>/dev/null || true
systemctl enable bluetooth 2>/dev/null || true

# Theming placeholder (dark purple glass) — user can customize
log "Deboron setup complete"
log "Log: /root/$LOG"
log "Reboot to select your desktop."
