# VM Setup Guide — Testing Archeron ISO (UEFI + BIOS)

## Prerequisites
- QEMU installed (headless or with GUI): `qemu-system-x86_64`, `qemu-img`
- For UEFI: OVMF firmware (`edk2-ovmf` on Arch, `ovmf` on Debian/Ubuntu)
- The built Archeron ISO (`out/archeron-*.iso`)

## 1. Install QEMU + OVMF

### Arch
```bash
sudo pacman -S qemu-desktop edk2-ovmf
```
### Debian/Ubuntu
```bash
sudo apt install -y qemu-system-x86 qemu-utils ovmf
```

## 2. BIOS boot test
```bash
qemu-system-x86_64 \
  -enable-kvm \
  -m 4096 -smp 4 \
  -cdrom out/archeron-*.iso \
  -boot d \
  -drive file=test-bios.qcow2,format=qcow2,if=virtio \
  -netdev user,id=net0 -device virtio-net-pci,netdev=net0
```
- Expected: GRUB menu appears, live environment boots to desktop/login.

## 3. UEFI boot test
```bash
# Use the 64-bit OVMF firmware
qemu-system-x86_64 \
  -enable-kvm \
  -m 4096 -smp 4 \
  -bios /usr/share/ovmf/x64/OVMF.fd \
  -cdrom out/archeron-*.iso \
  -boot d \
  -drive file=test-uefi.qcow2,format=qcow2,if=virtio \
  -netdev user,id=net0 -device virtio-net-pci,netdev=net0
```
- Expected: systemd-boot/GRUB UEFI menu, then live environment boots.

## 4. Test the installer (Calamares)
1. Boot the ISO (UEFI or BIOS).
2. Launch "Install Archeron" from the desktop menu.
3. Walk through: Language → Keyboard → Disk (erase / dual-boot / manual) → User → Install.
4. Verify cybersecurity tools checkbox, optional Advanced page (filesystem, kernel, swap, drivers).
5. Reboot into the installed system and confirm GRUB + os-prober dual-boot detection.

## 5. VirtualBox (alternative)
1. Create a new VM: Type = Linux, Version = Arch Linux (64-bit).
2. RAM ≥ 4096 MB, disk ≥ 20 GB (VDI, dynamically allocated).
3. Settings → Storage → attach the Archeron ISO to the optical drive.
4. For UEFI: Settings → System → Enable EFI (special OSes only).
5. Start the VM.

## 6. VMware (alternative)
1. File → New Virtual Machine → Typical.
2. Guest OS: Linux → Other Linux 5.x kernel 64-bit.
3. RAM ≥ 4096 MB, disk ≥ 20 GB.
4. Edit VM settings → CD/DVD → Use ISO image → point to Archeron ISO.
5. For UEFI: VM settings → Options → Advanced → Firmware type = UEFI.

## 7. Troubleshooting
- **Black screen / no boot**: ensure `-boot d` is set and ISO is attached to the CD drive.
- **UEFI not working**: verify OVMF path exists (`ls /usr/share/ovmf/x64/OVMF.fd`); on Arch it's under `/usr/share/edk2/x64/OVMF.fd`.
- **KVM permission denied**: add your user to the `kvm` group and re-login.
- **Slow performance**: add `-cpu host` for hardware acceleration.
- **No network in VM**: use `-netdev user` + `-device virtio-net-pci` (shown above).
