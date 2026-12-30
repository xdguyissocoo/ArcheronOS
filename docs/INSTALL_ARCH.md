# Step-by-Step: Building Archeron on an Arch Linux Host

## 1. Install build dependencies
```bash
sudo pacman -Syu
sudo pacman -S --needed archiso arch-install-scripts git base-devel \
  squashfs-tools xorriso dosfstools mtools
```

## 2. Clone the Archeron repo
```bash
git clone https://github.com/xdguyissocoo/ArcheronOS.git
cd ArcheronOS
```

## 3. Verify the logo is present
```bash
ls -la branding/logo.png
```

## 4. Build the ISO
```bash
sudo ./build.sh
```
- Wait 10–30 minutes (depending on network/CPU).
- Output: `out/archeron-*.iso` and `out/archeron-*.iso.sha256`.

## 5. Verify the checksum
```bash
cd out && sha256sum -c *.iso.sha256
```

## 6. (Optional) Test in QEMU locally — see docs/VM_SETUP.md

## Troubleshooting
- `mkarchiso: command not found` → install archiso: `sudo pacman -S archiso`
- `pacman: unable to lock database` → remove stale lock: `sudo rm /var/lib/pacman/db.lck`
- Calamares build fails → ensure `[archeron-local]` repo path in `archiso/airootfs/etc/pacman.d/archeron.conf` points to your built Calamares repo.
- Out of disk space → set `WORK_DIR` in `build.sh` to a partition with ≥ 10 GB free.
