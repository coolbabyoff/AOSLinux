# AOS — Plan d'implémentation session KDE « AOS » (Phase KDE fonctionnelle)

> Date : 2026-12-04
> Projet : AOS Operating System
> Agent : KDE Agent (phase interface graphique)

## 1. Objectif

Définir le plan d'implémentation de la session KDE Plasma « AOS » sous Wayland,
en tant que phase fonctionnelle distincte de la phase d'intégration (design).

## 2. Composants à construire

| Composant | Source | Périmètre |
|---|---|---|
| plasma-workspace (session) | KDE upstream | `startplasma-wayland`, fichiers de session |
| KWin (compositor Wayland) | KDE upstream | `kwin_wayland`, plugins, EGL/GBM |
| AOS Shell | AOS (déco) | applets, panel, menu — cf. `desktop/aos-shell/` |
| AOS First Start | AOS | wizard — cf. `desktop/first-start/` |
| AOS Control Center / Update / Toolkit | AOS | — |

## 3. Étapes

1. Cross-build de `plasma-workspace` + `kwin` avec toolchain cross AOS (`x86_64-aos-linux-gnu-gcc` 16.2.0, glibc 2.44, binutils).
2. Packaging des composants dans l'initramfs/rootfs AOS (`build/rootfs/`).
3. Wiring `ExecStart=/usr/bin/aos-kde-session` → `startplasma-wayland` (design: `build/kde/PLASMA-SESSION-STARTUP.md`).
4. Validation QEMU : session KDE Plasma Wayland fonctionnelle (compositor + bureau).
5. Tests interface : AOS Shell, Control Center, First Start.

## 4. Critères de sortie

- [ ] Session KDE Plasma « AOS » Wayland démarre depuis la chaîne systemd validée.
- [ ] Bureau fonctionnel (window management, panels, autostart).
- [ ] Aucune régression boot (lockdown, module sig).

## 5. État

- [x] Design session + unités + launcher (Phase KDE integration) ✅
- [x] Plan d'implémentation (Phase KDE fonctionnelle) — ce document
- [ ] Build compositor + session fonctionnelle — **phase à réaliser** (build cross KDE à planifier)
  - ⚠️ Préparation : sources KDE clonées (`build/kde/sources/{kwin,plasma-workspace}`), Qt6 requis (`/usr/lib/x86_64-linux-gnu/cmake/` sans Qt6, `qmake6` absent) → build cross **infeasible dans l'environnement courant sans ajout Qt6**.

## 6. Prochaines actions

- Lancer le build cross de `plasma-workspace` + `kwin` (Phase KDE fonctionnelle).
- Brancher la session dans l'ISO/rootfs et tester QEMU.
