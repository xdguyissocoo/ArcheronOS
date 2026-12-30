# Step-by-Step: Building Archeron on a Debian/Ubuntu-based Distro

> **Important:** `archiso` and `mkarchiso` are Arch-specific tools. They are not available in Debian/Ubuntu repositories and cannot be installed directly. The practical path on Debian/Ubuntu is to run an Arch Linux environment inside a VM or container, then build there.

## Option A — Arch Linux in a VM (recommended, simplest)

### 1. Install QEMU/KVM on Debian/Ubuntu
```bash
sudo apt update
sudo apt install -y qemu-kvm qemu-system-x86 qemu-utils virt-manager \
  libvirt-daemon-system libvirt-clients bridge-utils
sudo usermod -aG libvirt,kvm $USER
# log out and back in for group changes
```

### 2. Download an Arch Linux ISO
```bash
wget https://archlinux.org/download/ -O /tmp/arch.html
# or grab the latest ISO directly:
curl -LO https://mirror.rackspace.com/archlinux/iso/latest/archlinux-x86_64.iso
```

### 3. Create and boot an Arch VM
```bash
qemu-img create -f qcow2 arch-build.qcow2 40G
qemu-system-x86_64 -enable-kvm -m 8192 -smp 4 \
  -cdrom archlinux-x86_64.iso \
  -drive file=arch-build.qcow2,format=qcow2 \
  -boot d
```

### 4. Inside the Arch VM, follow docs/INSTALL_ARCH.md
Install Arch (or use the Arch ISO's live environment directly — the live ISO already has archiso available), clone the repo, and run `sudo ./build.sh`.

### 5. Copy the resulting ISO out of the VM
Inside the VM:
```bash
# serve it
python3 -m http.server 8000 --directory /path/to/ArcheronOS/out
```
On the host:
```bash
curl -O http://<vm-ip>:8000/archeron-*.iso
```

## Option B — Docker with an Arch image (advanced)
```bash
docker pull archlinux:latest
docker run -it --privileged --name archeron-build -v "$PWD":/workspace archlinux:latest bash
```
Inside the container:
```bash
pacman -Syu --noconfirm
pacman -S --noconfirm archiso arch-install-scripts git base-devel squashfs-tools xorriso
cd /workspace && sudo ./build.sh
```
Copy the ISO from the container with `docker cp archeron-build:/workspace/out/. ./out/`.

## Why not build directly on Debian/Ubuntu?
- Debian has no `mkarchiso` package.
- Arch's `pacman` expects Arch package databases; mixing it with `dpkg`/`apt` corrupts both.
- The ISO layout, initramfs, and bootloader configs are Arch-specific.
Use Option A or B instead.
