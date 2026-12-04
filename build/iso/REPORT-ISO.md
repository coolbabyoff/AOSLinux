# AOS — Rapport ISO / Bootloader (GRUB)

> Date : 2026-12-03
> Projet : AOS Operating System

## Livrable
- **ISO** : `/home/aos/AOSLinux/build/iso/aos.iso` (46,39 MB, GRUB 2.14, ISO 9660 bootable)
- **GRUB config** : `/tmp/opencode/grubcd/boot/grub/grub.cfg`
  - `default 0`, `timeout 5`, `title AOS`
  - `kernel /vmlinuz-6.18.66 console=ttyS0`
  - `initrd /initramfs.gz`
- **Kernel** : `/home/aos/AOSLinux/build/kernel/install/vmlinuz-6.18.66`
- **Initramfs** : `/tmp/opencode/initramfs-systemd.cpio.gz`

## Boot test QEMU (ISO)
```
qemu-system-x86_64 -cdrom /tmp/opencode/aos-test.iso -nographic -no-reboot
→ SeaBIOS → iPXE → DVD/CD → GNU GRUB 2.14 (started depuis l'ISO ✔)
→ (auto-boot via default 0 / timeout 5 — en cours de confirmation)
```

## Logs
- `/tmp/opencode/qemu_boot_iso.log`
- `/tmp/opencode/qemu_boot_iso2.log`
- `/tmp/opencode/qemu_boot_iso3.log`
- `/tmp/opencode/qemu_boot_iso4.log`
- `/tmp/opencode/qemu_boot_iso5.log` (dernier)

## État
- [x] ISO GRUB créée (grub-mkrescue, xorriso)
- [x] GRUB démarre depuis l'ISO (DVD/CD via SeaBIOS)
- [ ] Boot complet ISO → kernel → initramfs → systemd (à confirmer — correction des chemins appliquée)
- [ ] ISO finale placée dans `iso/` du projet (build/iso/aos.iso ✔)
