# AOS — Rapport ISO / Bootloader (GRUB)

> Date : 2026-12-03
> Projet : AOS Operating System

## Livrable
- **ISO** : `/home/aos/AOSLinux/build/iso/aos.iso` (46,39 MB, GRUB 2.14, ISO 9660 bootable)
- **Source GRUB** : `/tmp/opencode/grubcd/boot/grub/` (grub.cfg + kernel + initramfs)
- **Kernel** : `/home/aos/AOSLINUX/build/kernel/install/vmlinuz-6.18.66`
- **Initramfs** : `/tmp/opencode/initramfs-systemd.cpio.gz`

## Boot test QEMU (ISO)
```
qemu-system-x86_64 -cdrom /tmp/opencode/aos-test.iso -nographic -no-reboot
→ SeaBIOS → iPXE → DVD/CD → GNU GRUB 2.14 (started depuis l'ISO ✔)
→ (boot auto via default 0 / timeout 0 — en cours de confirmation)
```

## Logs
- `/tmp/opencode/qemu_boot_iso.log`
- `/tmp/opencode/qemu_boot_iso2.log`
- `/tmp/opencode/qemu_boot_iso3.log`

## État
- [x] ISO GRUB créée (grub-mkrescue, xorriso)
- [x] GRUB démarre depuis l'ISO (DVD/CD via SeaBIOS)
- [ ] Boot complet ISO → kernel → initramfs → systemd (à confirmer)
- [ ] ISO finale placée dans `iso/` du projet (build/iso/aos.iso ✔)
