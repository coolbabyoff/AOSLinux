# AOS - Conception des animations de l'AOS Shell

> Document de conception — Interface graphique AOS (GUI Agent)
> Périmètre : `desktop/aos-shell/`, animations des composants shell (lanceur, panel, overlay, notifications, thème, onboarding)
> Statut : Phase de conception (livrable Phase GUI — Étape 2 — « Animations ultra-fluentes »)

## 1. Vision

L'**AOS Shell** est la couche de personnalisation visuelle au-dessus de KDE Plasma. Ses
animations doivent donner l'impression d'un système **instantané et ultra-fluent**, sans
latence perceptible, tout en restant discrètes (motion with purpose : feedback, contexte,
direction — jamais motion décorative gratuite).

Philosophie produit : chaque animation est **justifiée**, **rapide** (150–400 ms), **GPU-accelerée**.

## 2. Principes directeurs

- **Durées courtes** : 150–400 ms en usage standard ; micro-interactions ≤ 120 ms.
- **Easings standards** : `OutCubic`, `InOutCubic`, `OutExpo`, `OutBack` (Qt Quick) ; spring
  custom pour feedbacks d'impact.
- **GPU-first** : Qt Quick RHI (OpenGL ES 3 / Vulkan) côté QML ; KWin OpenGL/EGL côté fenêtres.
- **Reduced motion** : variantes allégées (voir `desktop/ANIMATION-TECHNIQUES.md` §6).
- **Fallback** : états statiques comprenables si animation indisponible.

## 3. Inventaire des animations clés

| ID | Animation | Zone | Type | Entrée / Sortie | Durée | Easing | Motion réduite |
|---|---|---|---|---|---|---|---|
| ANIM-01 | Lanceur AOS open / close | Lanceur / overview | QML (scale + opacity) + KWin si fenêtre | Scale 0.94→1 + fade ; close inverse | 220 ms | OutCubic / InCubic | fade seul, 120 ms |
| ANIM-02 | Panel taskbar / quick settings | Panel / tray | QML (scale + fade origin top-right) | Popup scale 0.95→1 + fade | 200 ms | OutCubic | fade seul |
| ANIM-03 | Overlay overview / dock | Overlay | QML (fade + zoom + stagger) | Fade 0→1 + tiles stagger | 300 ms | OutCubic | tiles sans stagger, fade |
| ANIM-04 | Toast / notification | Notifications | QML (slide + fade) | Slide from top + fade | 250 ms / 200 sortir | OutExpo | slide remplacé par fade |
| ANIM-05 | Écran de verrouillage / unlock | Lock screen | KWin + QML | Blur + scale/fade | 250 ms | OutCubic | fade seul |
| ANIM-06 | Changement de thème / wallpaper | Global | QML (crossfade surfaces) + KWin | Crossfade panneaux/fenêtres | 300 ms | InOutCubic | crossfade simplifié (instant + fade léger) |
| ANIM-07 | Hints onboarding / tooltip / menu | Shell overlay | QML (fade + slide) | Fade + slide depuis bord | 300 ms | OutCubic | fade seul |

## 4. Détail des animations clés

### 4.1 ANIM-01 — Lanceur AOS (open / close)

- **Open** (overlay plein écran « AOS Overview ») : `opacity` 0→1 + `scale` 0.94→1 (origin
  centré bas ou centré selon design), fond diffuse optionnel (overlay opacity).
- **Stagger des tuiles** : chaque tuile enchaîne fade + scale avec `startDelay` séquentiel
  (ex. +40 ms par index), durée unitaire 160 ms.
- **Close** : animation inverse (easing `InCubic`), durée 220 ms, réutilise l'état de fermeture.
- **Implementation** : surface QML + gestion d'état ; si le lanceur est une fenêtre KWin, la
  transition open/close est pilotée par KWin (cf. §2) avec fondu QML du contenu.

### 4.2 ANIM-02 — Panel / quick settings

- Popup : scale 0.95→1 + opacity, origin top-right (ou emplacement configuré), 200 ms `OutCubic`.
- Masquage auto / fermeture : slide + fade vers le bord, 250 ms `InCubic`.
- Indicateur de fenêtre active (taskbar) : pulse subtile (opacity), 150 ms, non bloquant.

### 4.3 ANIM-03 — Overlay overview / dock

- Ouverture : fade + zoom doux (scale 0.96→1), tiles : fade + scale avec stagger (300 ms total).
- Fermeture : inverse.

### 4.4 ANIM-04 — Toast / notification

- Entrée : slide vertical (y +20 → 0) + fade, 250 ms `OutExpo`.
- Sortie auto (dismiss) : fade, 200 ms.
- Empilement : slide coordonnée selon pile.

### 4.5 ANIM-05 — Écran de verrouillage / unlock

- Hybridation KWin (blur + scale) + QML (fade contenu) ; logo : animation optionnelle
  (breathe) — désactivée en reduced motion.

### 4.6 ANIM-06 — Changement de thème

- Crossfade des surfaces QML animées (panneaux, cartes) : opacity intermediaire, 300 ms
  `InOutCubic`. Wallpaper : géré par le compositor / wallpaper provider (hors QML).
- Couleurs : bascule de thème + transition visuelle via crossfade (pas de flicker).

### 4.7 ANIM-07 — Hints onboarding / tooltip / menu contextuel

- Hint carte : slide + fade depuis bord bas/haut, 300 ms, durée de vie limitée.
- Tooltip : fade + slide court (120 ms).

## 5. Cycle de vie des animations (états)

- **Open / close** : séquences déclaratives via `Transitions` (state machine shell).
- **Reduced motion** : mapping par animation (table §3) — source unique : `aos.animations.*`.
- **Skip / non-blocant** : le wizard (cf. `desktop/first-start/README-ANIMATIONS.md`) gère ses
  propres transitions ; le shell doit tolérer état idle sans animation lourde.

## 6. Budget performances par animation

| Animation | Layers / repaint | Notes perf |
|---|---|---|
| ANIM-01 | 1 overlay + stagger | éviter layer cache si items < seuil ; sinon borner cache |
| ANIM-02 | overlay top-right | scale via transform (GPU) |
| ANIM-03 | overlay + tiles | stagger = N × small animation, ok si N < 30 |
| ANIM-04 | overlay | opacity + translate (GPU) |
| ANIM-05 | KWin + QML | blur KWin (GPU), fade QML (GPU) |
| ANIM-06 | crossfade | opacity only |

Toute animation doit rester **opacité / scale / rotation / translate** (transform, GPU) ; aucun
ne doit animer `x/y`/`width`/`height` en layout.

## 7. Critères d'acceptation (Phase GUI — Étape 2, animations shell)

- [ ] Toutes les animations clés ANIM-01…ANIM-07 définies avec durées/easings réalistes.
- [ ] Backend GPU validé (Qt Quick RHI + KWin OpenGL) pour les surfaces shell.
- [ ] Durées dans les bornes 150–400 ms (+ micro ≤ 120 ms) ; easings standards.
- [ ] Reduced motion pris en charge (shell + wizard).
- [ ] Budget frame : 60 fps cible, dropped frames < 1 %.
- [ ] Fallback documenté (software / X11 / états statiques).
