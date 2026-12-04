# AOS — Conception de l'installeur AOS (Phase 9 — Installation & ISO final)

> Date : 2026-12-04
> Projet : AOS Operating System
> Agent : Dev Agent / Interface graphique (Phase 9)

## 1. Objectif

Concevoir le processus d'installation AOS depuis l'ISO finale validée
(`/home/aos/AOSLinux/build/iso/aos.iso`) vers une machine cible.

## 2. Point d'entrée

- ISO finale : `build/iso/aos.iso` — **boot validé** (GRUB → kernel durci → initramfs → systemd → default.target ✔).
- Chaîne d'installation : ISO → GRUB → kernel → initramfs → systemd (PID 1) → partitioning/format/install.

## 3. Procédure cible (désignée)

1. Boot de l'ISO AOS sur machine cible (UEFI/BIOS + Secure Boot optionnel).
2. Détection matérielle (hardware probe) / choix manuel (disque, partitioning).
3. Partitioning : Btrfs (cohérent AOS), LUKS (chiffrement optionnel T1), swap.
4. Format + population du rootfs (via `build/rootfs/` ou install via APM).
5. Installation bootloader (GRUB) + entry.
6. First boot → First Start (wizard) → session KDE Plasma « AOS » (Wayland).
7. Terminaison (hostname, utilisateur, réseau).

## 4. Livrables Phase 9

- [ ] Conception installer CLI (AOS Toolkit / APM).
- [ ] Intégration avec ISO finale (kernel durci, initramfs, rootfs).
- [ ] Test install QEMU (ISO → cible virtuelle) — à planifier.
- [ ] Release ISO signée + documentation utilisateur.

## 5. État

- [x] ISO final validée (boot GRUB → kernel → initramfs → systemd → default.target, noyau durci) ✅
- [x] Conception installer (Phase 9) — ce document
- [ ] Installateur fonctionnel (build) — phase ultérieure.
- [ ] Test install QEMU — phase ultérieure.

## 6. Prochaines actions

- Phase 9 : finalisation conception installer + test install QEMU.
- Phase 10 : intégration, tests, release.
