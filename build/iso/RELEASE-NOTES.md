# AOS — Notes de version (pré-release — Phase 10)

> Projet : AOS Operating System — « Linux Power. Everyone Simplicity. »

## AOS Pre-release — état (2026-12-04)

### Sommaire

| Composant | Version | Statut |
|---|---|---|
| Kernel | Linux **6.18.66** (x86_64-aos-linux-gnu) — durci (lockdown, module sig, debug off) | ✅ Validé + boot QEMU OK |
| Init | systemd **262.2** (cross AOS) | ✅ Boot OK |
| Desktop | KDE Plasma **6.8** (planifié) / KWin Wayland (build Qt6 bloqué) | 🟡 Design OK, fonctionnelle à finaliser |
| ISO | `build/iso/aos.iso` — GRUB → kernel → initramfs → systemd → default.target | ✅ **Boot complet validé (sans erreur)** |

### Fonctionnalités livrées (pré-release)

- **Boot AOS complet, durci et validé** :
  - Chaîne : GRUB ISO → `linux /boot/vmlinuz-6.18.66 console=ttyS0` → `initrd /boot/initramfs.gz`
    → kernel 6.18.66 (cross GCC 16.2.0, GNU ld 2.47) → lockdown integrity → systemd → `default.target [ OK ]`.
  - `Startup finished in ~4.2s` (kernel + userspace).
  - ISO finale : `/home/aos/AOSLinux/build/iso/aos.iso` (44,46 MB) — md5 `4ae4ccccdda1bd4672c9ee8f30472afe`, sha256 `8949d94d5b01d5198118a02b57b87984d4a63590e0062da22d3bffd5fd93c2da` (cf. `SHA256SUMS`).
- **Hardening kernel** : lockdown integrity (`SECURITY_LOCKDOWN_LSM/EARLY`, `LOCK_DOWN_KERNEL_FORCE_INTEGRITY`),
  module signing SHA-512/RSA (`MODULE_SIG_FORCE`), debug kernel off.
- **Hardening init/userland** : systemd manager hardening (PrivateTmp, PrivateDevices, ProtectHome,
  ProtectKernelTunables/Logs, ProtectControlGroups), firewall nftables default-deny inbound.
- **Wiring graphique** : `default.target → graphical.target → graphical-session.target →
  aos-desktop.service → /usr/bin/aos-kde-session → startplasma-wayland`.

### Restants avant release complète

1. Session KDE Plasma fonctionnelle (Wayland) — build compositor (Qt6 cross requis — bloqué env).
2. First Start opérationnel, Installer fonctionnel, Update/Toolkit/Recovery/Language/Driver managers.
3. Audit CVE finalisé (Phase 7).
4. ISO signée GPG, tests install QEMU, release beta/GA.

## 5. Notes de conception

- Le desktop AOS repose sur KDE Plasma / Wayland via une couche fine AOS (Shell, Control Center,
  First Start) — cf. `docs/ARCHITECTURE.md`, `desktop/README-DESKTOP.md`.
- Le système est destiné à une installation indépendante (format `.aos`, dépôts AOS) — APM (Phase 5).

## 6. Conclusion

AOS pré-release : **système base bootable, durci et fonctionnel sans erreur** (GRUB → kernel →
initramfs → systemd), avec la chaîne graphique conçue et le socle KDE Plasma / Wayland en cours
de finalisation fonctionnelle.
