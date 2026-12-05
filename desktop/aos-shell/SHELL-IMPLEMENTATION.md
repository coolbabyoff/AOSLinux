# AOS — Conception implémentation AOS Shell (Phase GUI — Shell AOS)

> Date : 2026-12-04
> Projet : AOS Operating System
> Agent : Interface graphique (Phase GUI)

## 1. Objectif

Définir le plan d'implémentation du **AOS Shell** (couche de personnalisation visuelle
et de composition au-dessus de KDE Plasma), en tant que phase distincte de la phase
d'intégration (design) et de la phase fonctionnelle (compositor).

## 2. Positionnement

- KDE Plasma reste le gestionnaire de fenêtres/compositor.
- L'AOS Shell *décore* Plasma avec l'identité AOS (bleu `#172B8C`, panneau, menu, dock)
  sans réinventer Plasma.
- Personnalisation avancée reste accessible via KDE System Settings.

## 3. Composants (implémentation design)

| Composant | Fichier design | Responsable |
|---|---|---|
| Identité visuelle (palette, typo, logo) | `desktop/aos-shell/README-AOS-SHELL.md` | GUI |
| Lanceur AOS (menu, animations ANIM-01) | `desktop/aos-shell/README-AOS-SHELL.md`, `README-ANIMATIONS.md` | GUI |
| Panel / barre des tâches, quick settings | `desktop/aos-shell/README-AOS-SHELL.md` | GUI |
| Widgets | `desktop/aos-shell/components/widgets/` | GUI |
| Thème | `desktop/aos-shell/themes/` | GUI |
| Animations | `desktop/aos-shell/README-ANIMATIONS.md` | GUI |

## 4. Méthodes

- **Qt Quick / QML** pour shell UI (widgets, panel, lanceur) — nécessite Qt dans le
  sysroot AOS (à valider avec toolchain).
- **KWin scripts / Plasma applets** pour compositor/panel au niveau KDE.
- Intégration session : autostart via session Plasma « AOS » (cf. `build/kde/PLASMA-SESSION-STARTUP.md`).

## 5. Critères de sortie

- [ ] AOS Shell visible dans la session KDE Plasma « AOS » (Wayland).
- [ ] Lanceur AOS + panel fonctionnels.
- [ ] Aucune régression avec le shell Plasma par défaut.

## 6. État

- [x] Conception Shell (design) ✅ (`desktop/aos-shell/`)
- [x] Implémentation Shell (design) — ce document
- [x] Implémentation Shell (QML partielle — design-level) :
  - ANIM-01 — Lanceur AOS overlay : `desktop/aos-shell/declarative/AOSLauncher.qml` ✅
  - ANIM-02 — Quick Settings / panel popup : `desktop/aos-shell/declarative/AOSQuickSettings.qml` ✅
  - ANIM-04 — Toast / notification : `desktop/aos-shell/declarative/AOSNotifications.qml` ✅
  - ANIM-05 — Lock screen / unlock : `desktop/aos-shell/declarative/AOSLockScreen.qml` ✅
- [ ] Implémentation Shell (code/build complète — Qt6 + compositor KDE Wayland) — phase
      fonctionnelle ultérieure (cf. `build/kde/PLASMA-IMPLEMENTATION.md` — build cross bloqué
      sur Qt6 dans l'environnement courant).
