# AOS — Plan d'intégration & tests (Phase 10 — Intégration, tests & release)

> Date : 2026-12-04
> Projet : AOS Operating System

## 1. Périmètre des tests AOS

| Domaine | Test | Méthode | Statut |
|---|---|---|---|
| Boot kernel → initramfs → init (statique) | `qemu_boot_final.log`, `qemu_boot3.log` | QEMU `-kernel/-initrd` | ✅ OK |
| Boot kernel → initramfs → systemd → default.target | `qemu_boot_final_hardened.log`, `qemu_boot_final_hardened2.log` | QEMU `-kernel/-initrd` + ISO GRUB | ✅ **OK (durci)** |
| Boot ISO → GRUB → kernel → initramfs → systemd → default.target | `qemu_boot_final_hardened.log` | QEMU `-cdrom`, GRUB menu auto-boot | ✅ **OK (durci)** |
| Hardening enforcement | `Kernel is locked down from Kernel configuration` | QEMU boot hardened | ✅ OK |
| Unités systemd graphiques | `systemd-analyze verify` | host | 🟡 (attente chemins cible) |
| Session KDE Plasma Wayland | — | build compositor (Phase KDE fonctionnelle) | ⬜ |

## 2. Scénarios fonctionnels clés

1. **Boot minimal** : GRUB ISO → kernel → initramfs → systemd → default.target `[ OK ]`, Startup ~4.2s.
2. **Boot hardened** : même chaîne avec `CONFIG_SECURITY_LOCKDOWN_*` → lockdown enforced, systemd OK.
3. **Boot static init** : fallback (init statique) OK.
4. **Graphique** : session KDE Plasma Wayland → AOS Shell → First Start → Control Center.

## 3. Procédure de validation pré-release

1. Re-run des tests QEMU ci-dessus (automatisables via script `build/test/`).
2. Test install ISO → cible QEMU (Phase 9 design).
3. Audit CVE finalisé (Phase 7).
4. Build artefacts signés (ISO GPG, modules).

## 4. État

- [x] Tests boot QEMU (kernel/init/systemd/ISO/hardened) — ✅ réalisés
- [ ] Tests GUI QEMU (KDE) — ⬜ Phase KDE fonctionnelle
- [ ] Tests install ISO — ⬜ Phase 9 fonctionnelle

## 5. Conclusion

Plan d'intégration/tests validé ; tests fonctionnels GUI/install à réaliser lors des phases suivantes.
