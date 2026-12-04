# AOS - Architecture desktop (KDE Plasma / Wayland / AOS Shell)

> Document d'architecture desktop — Interface graphique AOS (GUI Agent)
> Périmètre : `desktop/`, `build/kde/` (hors design), `iso/`
> Statut : Phase de conception (livrable Phase GUI — Étape 1) + intégration boot graphique en cours

## 1. Vue d'ensemble

```
┌─────────────────────────────────────────────────────────────┐
│  AOS First Start        (onboarding / wizard)                │
│  AOS Shell               (personnalisation KDE Plasma)       │
│  AOS Control Center     (configuration graphique)           │
├─────────────────────────────────────────────────────────────┤
│  KDE Plasma (compositor + gestion des fenêtres)             │
│  Wayland (protocole de display)                             │
├─────────────────────────────────────────────────────────────┤
│  systemd (session desktop, services)                       │
└─────────────────────────────────────────────────────────────┘
```

Le desktop AOS est une **couche logicielle fine** au-dessus du socle KDE
Plasma / Wayland :

- **KDE Plasma** : gestionnaire de fenêtres, compositor (KWin), applets.
- **Wayland** : protocole de display de session (session « AOS » Wayland).
- **AOS Shell** : identité visuelle, widgets, menu, thème AOS.
- **AOS First Start** : wizard d'onboarding.
- **AOS Control Center** : configuration système graphique.

## 2. Intégration KDE Plasma + Wayland

| Aspect | Décision / spécification (conception) |
|---|---|
| Session | Session Wayland KDE Plasma nommée « AOS » (à définir côté KDE Agent) |
| Compositor | KWin en mode Wayland |
| Affichage | Wayland (DRM/KMS + GBM/EGL), fallback X11 documenté en cas de fallback pilote |
| Démarrage | Direct via systemd (graphical-session.target → aos-desktop.service → startplasma-wayland) — décision AOS (cf. `build/kde/REPORT-KDE-SESSION.md`), pas de display manager intermédiaire |
| Services | systemd user units pour applets, notifications, etc. |

## 3. Gestion des fenêtres

- Règles par application via AOS Control Center / KDE rules (fenêtre manquante,
  taille, prioré).
- Focus, deep-linking : comportements KDE Plasma (tiling/share).
- Accessibilité fenêtrée : navigation clavier, focus suivi.

## 4. Session management

- Gestion des sessions (Plasma AOS, KDE, AOS First Start autonome).
- Déconnexion / verrouillage / hibernation avec persistence desktop state
  (KDE session management).
- Redémarrage propre du shell AOS.

## 5. Contrats entre couches

- `first-start → shell/aos-shell`, `first-start → control-center`
- `aos-shell → kde/plasma (applets)`, `aos-shell → theme`
- `control-center → system tools (update, driver manager)`

## 6. Livrables Phase GUI associés

- `desktop/first-start/README-FIRST-START.md`
- `desktop/aos-shell/README-AOS-SHELL.md`
- `desktop/control-center/README-CONTROL-CENTER.md`
- `desktop/control-center/declarative/` (implémentation QML — phase fonctionnelle)
- `desktop/ANIMATION-TECHNIQUES.md` (backend Qt Quick / KWin / Wayland)
- `desktop/aos-shell/README-ANIMATIONS.md` (animations clés shell)
- `desktop/first-start/README-ANIMATIONS.md` (animations wizard)

## 7. Critères d'acceptation

- [x] Session Plasma AOS Wayland documentée et cohérente avec build/kde. (Intégration unitaires boot : OK — cf. `build/kde/REPORT-KDE-SESSION.md`; session fonctionnelle : phase KDE ultérieure.)
- [ ] Gestion fenêtres et session management définies.
- [ ] Contrats inter-couches notés.
