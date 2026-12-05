# AOS — Release Readiness & Check-list (Phase 10 — Intégration, tests & release)

> Date : 2026-12-04
> Projet : AOS Operating System

## 1. État des livrables majeurs

| Livrable | Chemin | État |
|---|---|---|
| Kernel AOS durci | `build/kernel/install/vmlinuz-6.18.66` (+ bzImage) | ✅ Build + boot validé |
| Initramfs systemd AOS | `build/initramfs/initramfs-systemd.cpio.gz` | ✅ Validé |
| ISO AOS finale | `build/iso/aos.iso` | ✅ Build + boot validé (noyau durci) |
| Chain boot graphique | `build/systemd/units/{aos.target,graphical-session.target,aos-desktop.service}` | ✅ Design + verify OK |
| Session KDE Plasma AOS | `build/kde/{REPORT-KDE-SESSION.md,aos-kde-session.sh,PLASMA-SESSION-STARTUP.md}` | 🟡 Design OK → fonctionnelle (build compositor bloqué Qt6) |
| Hardening | `build/systemd/systemd.conf`, `build/security/*`, kernel lockdown | 🟡 Phase 1+2 OK, audit (Phase 3) OK (assessment initial) |
| First Start | `desktop/first-start/*` | 🟡 Design OK → fonctionnelle |
| Installer | `installer/INSTALLER-INTEGRATION.md` | 🟡 Design OK → fonctionnelle |
| Release notes / checksums | `build/iso/{RELEASE-NOTES.md,SHA256SUMS}` | 🟡 Draft (Phase 10) |

## 2. Critères de release (check-list)

- [x] Boot AOS validé (kernel → initramfs → systemd → default.target) — ✅ 2026-12-04
- [x] Kernel lockdown + module signing enforced — ✅ 2026-12-04
- [ ] ISO finale signée (GPG) — ⬜ Phase 10
- [ ] Installer fonctionnel (ISO → cible) — ⬜ design OK, fonctionnel ⬜
- [ ] Desktop KDE Plasma fonctionnelle (Wayland) — ⬜ design OK, fonctionnelle ⬜
- [ ] First Start opérationnel — ⬜ design OK, fonctionnelle ⬜
- [ ] Audit CVE finalisé — ⬜ assessment OK (finalisation enrichie)
- [ ] Tests d'intégration (QEMU boot, GUI) — ⬜ partiel (boot ✅, GUI ⬜)

## 3. Procédure de release envisagée

1. Finaliser phases 8/9 fonctionnelles (First Start, Installer, KDE).
2. Signer ISO (MD5/SHA + GPG) et artefacts.
3. Publication repo + documentation.
4. Bêta/GA selon validation utilisateur.

## 4. État

- **Release n'est PAS encore ouverte** — conditions de sortie à remplir.
- Prochaine action : finalisation fonctionnelle (KDE / First Start / Installer) puis release.
