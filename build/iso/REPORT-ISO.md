# AOS — Rapport ISO / Bootloader (GRUB)

> Date : 2026-12-04
> Projet : AOS Operating System

## Livrable
- **ISO** : `/home/aos/AOSLinux/build/iso/aos.iso` (44,99 MB — GRUB 2.14, ISO 9660 bootable)
- **GRUB config** : `/tmp/opencode/grubcd/boot/grub/grub.cfg`
  - `set default=0`, `set timeout=5`, `insmod linux`
  - `menuentry "AOS" { linux /boot/vmlinuz-6.18.66 console=ttyS0; initrd /boot/initramfs.gz }`
- **Kernel** : `/home/aos/AOSLinux/build/kernel/install/vmlinuz-6.18.66`
- **Initramfs** : `/home/aos/AOSLinux/build/initramfs/initramfs-systemd.cpio.gz`

## Boot test QEMU (ISO) — DERNIER TEST : ✅ **BOOT COMPLET VALIDÉ**

```bash
timeout 150 qemu-system-x86_64 -cdrom /tmp/opencode/aos-test.iso -nographic -no-reboot
→ SeaBIOS → iPXE → DVD/CD → GNU GRUB 2.14
→ menu AOS (countdown auto-boot OK) → insmod linux OK → linux /boot/vmlinuz-6.18.66 OK → initrd OK
→ [ 0.000000] Booting paravirtualized kernel on bare hardware
→ [ 1.x] Unpacking initramfs... → Freeing initrd memory
→ [ 4.118] systemd[1]: systemd 262.2 running in system mode
→ systemd: Queued start job for default target default.target → **Reached target default.target. [ OK ]**
→ Startup finished in 2.979s (kernel) + 1.290s (userspace) = **4.270s**
→ Aucune erreur de boot, aucun panic
```

## Erreurs de boot corrigées (historique → final)

| Erreur initiale | Cause | Correction | Statut |
|---|---|---|---|
| Initramfs sans répertoires | cpio incomplet | rebuild `find -mindepth 1` | ✅ Résolu |
| `bash` libncursesw KO | loader/libs | init **statique** | ✅ Résolu |
| `Failed to mount API filesystems` | systemd sans libmount | rebuild `-Dlibmount=enabled` | ✅ Résolu |
| GRUB : `can't find command 'kernel'` / `file not found` | chemins kernel/initrd (`/vmlinuz` → `/boot/vmlinuz`) + handling module `linux` | `insmod linux` + `linux /boot/vmlinuz-6.18.66` + `initrd /boot/initramfs.gz` | ✅ **RÉPARÉ (boot validé)** |

## État final

- [x] ISO GRUB créée (grub-mkrescue, xorriso) — source : `/tmp/opencode/grubcd`
- [x] GRUB démarre depuis l'ISO (DVD/CD via SeaBIOS) ✔
- [x] **Boot complet ISO → GRUB → kernel → initramfs → systemd → default.target VALIDÉ SANS ERREUR** (test 2026-12-04, log `qemu_boot_iso13.log`)
- [x] Boot systemd → default.target ✔ (`Startup finished in 4.270s`)
- [x] Boot static init ✔
- [x] ISO finale dans `build/iso/aos.iso`

## Notes
- `systemd: Failed to copy os-release for propagation, ignoring: No such file or directory` — informationnel (absence de /usr/lib/os-release dans l'initramfs).
- `systemd: System is tainted: unmerged-usr` — informationnel (cohérence usrmerge).

## Prochaines étapes

1. **Phase KDE fonctionnelle** : session KDE Plasma Wayland derrière le `default.target` validé.
2. Phase sécurité (durcissement kernel) → Phase installer → Release.

## Logs
- `/tmp/opencode/qemu_boot_iso13.log` (dernier — ✅ validé)
- `/tmp/opencode/qemu_boot_iso*.log` (historique)
- `/tmp/opencode/toc.txt`
