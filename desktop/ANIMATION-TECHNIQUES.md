# AOS - Techniques d'animation (backend Qt Quick / KWin / Wayland)

> Document technique — Interface graphique AOS (GUI Agent)
> Périmètre : `desktop/`, spécifications backend des animations (Qt Quick / KWin / compositor)
> Statut : Phase de conception (livrable Phase GUI — Étape 2 — « Animations ultra-fluentes »)

## 1. Résumé exécutif

Objectif Phase GUI — Étape 2 : **« BOUCUP d'animations très fluides »** pour l'AOS Shell et
le First Start, **sans sacrifier les performances**.

Décisions de conception actées :

- **Backend déclaratif Qt Quick (QML)** pour tout le contenu UI animé (panels, lanceur,
  wizard, overlays, notifications, feedbacks) : animations purement déclaratives
  (`Animation`, `Transitions`, `Animator`, `PropertyAnimation`…), source de vérité unique
  au moment du rendu GPU.
- **KWin (compositor Wayland)** pour les transitions de fenêtres (open/close/minimize) et
  les effets système (blur, écran de verrouillage) via les modules d'effets intégrés.
- **Compositing GPU obligatoire** : Qt Quick via RHI (OpenGL ES 3 / Vulkan / Metal), KWin via
  OpenGL/EGL sous Wayland — fallback logiciel documenté.
- **Budget de frame** : cible **60 fps** (frame ≤ ~16,7 ms, objectif ≤ ~12 ms en animation),
  tolérance aux dropped frames **< 1 %**.
- **Durées** : bornes **150–400 ms** en usage standard, micro-interactions ≤ 120 ms.
- **Easings** : easings cubic standards ; spring custom (physique) réservé aux feedbacks.
- **Reduced motion** : préférence système + override AOS (`aos.animations.*`), durées ≤ ~100 ms
  ou motion supprimée.
- **Fallback** : Qt Quick software rendering, KWin fallback X11/basic, durées réduites,
  états statiques comprenables.

## 2. Responsabilités par couche

| Animation | Couche responsable | Technologie | Exemple AOS |
|---|---|---|---|
| Ouverture / fermeture / minimise fenêtre | KWin | Effets KWin (Open / Close / Slide / MagicLamp…) | `build/kde/` + overrides AOS |
| Panneau taskbar / quick settings | QML | `Animation` / `Transitions` | `aos-panel` |
| Lanceur AOS (overview / dock) | QML (+ fenêtre KWin) | scale + opacity + stagger | `aos-launcher` |
| Wizard First Start (étapes) | QML | slide + fade directionnel | `AOSWizard` |
| Toast / notification | QML | opacity + translation | `AOSToast` |
| Blur / lock screen | KWin + QML | blur GPU (KWin / MultiEffect) | `aos-lock` |
| Changement de thème / wallpaper | QML + KWin | crossfade UI / wallpaper provider | `aos-theme` |

Règle de répartition : **fenêtres tierces (apps KDE) → KWin** ; **surfaces shell/wizard → QML**.
Le shell AOS ne réinvente pas le compositor : il pilote ses propres animations QML, et délègue
les transitions de fenêtres à KWin conformément à `desktop/README-DESKTOP.md`.

## 3. Qt Quick — patterns d'animation déclaratives

### 3.1 API QML recommandée

```qml
import QtQuick 2.15

// Animation simple (fade / scale / slide) — déclaratif, GPU-friendly
Animation {
    target: panel
    property: "opacity"
    from: 0.0
    to: 1.0
    duration: 240
    easing.type: Easing.OutCubic
}

// Animation multi-propriétés (scale + opacity en une frame)
ScaleAnimation { ... }
OpacityAnimation { ... }

// Transitions d'état (open/close, show/hide)
Transition {
    // déclenche quand l'état change
}
```

- **Préférence `Animator`** (Qt Quick, 5.12+) pour les propriétés de style multi-champs
  (opacity/scale/rotation) : une seule source de vérité, exécution vsync.
- **Keyframes** (`KeyValues`) pour les motions complexes (stagger, overshoot) sans boucles.
- **Stagger** : délégation enfants avec `startDelay` via groupes séquentiels ou animation
  parente + offsets de delégation — jamais de timers impératifs.

### 3.2 GPU acceleration (Qt Quick)

- Renderer RHI : **OpenGL ES 3 / Vulkan / Metal** ; fallback logiciel automatique.
- **Canvas** : effets bitmap/GPU (gradients, blurs légers) via canvas 2D accélérée GPU plutôt
  que QML repaints CPU.
- **MultiEffect** (Qt 6.5+) pour blur composé : mode performance conservateur ; réserver le
  blur lourd aux surfaces petites (panels, toasts), le blur fenêtre lourd au KWin.
- **Layer caching** : `Layer.enabled` + `Layer.smooth` uniquement si nécessaire ; borné
  (maximum de layers / cache size) pour éviter les fuites mémoire GPU.

### 3.3 Anti-patterns à proscrire

- Animer `width` / `height` par `Animation` → thrash de layout CPU ; préférer
  opacity / scale / rotation + échange d'items.
- `Timer` impératif pour animer du visuel (au lieu d'`Animation`/Animator).
- Opacité + translation simultanée sur arbre dense : mesurer et simplifier (max depth animé).

## 4. KWin / Wayland — animations de fenêtres et compositor

- Session : Wayland KDE Plasma « AOS » ; KWin en mode OpenGL (GBM/EGL), vsync.
- Transitions fenêtres : modules d'effets KWin (`Open`, `Close`, `Slide`, `Fade`,
  `MagicLamp`, …) configurables via KConfig (`kwinrc` / fichiers d'effets).
- Overrides AOS : thème d'animations AOS définissable côté KDE (cf. `desktop/aos-shell/themes/`,
  périmètre design).
- Lock screen / déverrouillage : hybride KWin (blur + scale) + QML (fade contenu).
- Fallback : X11 / basic compositing (opacité simple, durées réduites).

## 5. Timing, durées, easings, physique

### 5.1 Presets de durées (ms)

| Preset | Durée | Usage |
|---|---|---|
| Micro-interaction | 80–120 | hover, press feedback, focus ring |
| Standard | 180–220 | bouton, toggle, menu open/close |
| Panel / overlay | 240–300 | quick settings, panel, popup |
| Fenêtre (KWin) | 180–250 | open / close / minimize |
| Onboarding / étape | 300–350 | transitions wizard |
| Toast / notification | 250–300 entrées, 200 sortie | auto-dismiss |

### 5.2 Easings

| Easing | Usage |
|---|---|
| `Easing.OutCubic` | entrées (panel, overlay, launcher) |
| `Easing.InOutCubic` | transitions directionnelles (wizard) |
| `Easing.OutExpo` | entrées lumineuses (toast, overlay) |
| `Easing.OutBack` | micro-oscillation subtile (icône press) |
| Spring custom | feedbacks d'impact (lanceur, panel hover) |

Easings cubic standards : cubic-bezier (0.0, 0.0 / 0.2, 1.0 …) — implémentables via
`Easing` de Qt Quick ou courbes paramétrées (CubicBezierAnimation / KeyValues).

### 5.3 Spring physics (custom)

Qt Quick ne fournit pas de spring natif en QML : implémentation custom recommandée
(type QML dédié ou KeyValues paramétrés). Paramètres par défaut proposés :
`stiffness ≈ 170`, `damping ≈ 26`, overshoot initial contrôlé.

## 6. Reduced motion & accessibilité

- Source : préférence système (OS) + override AOS (`aos.animations.reducedMotion`, synchro
  KConfig / Plasma).
- Mapping :
  - durées → ≤ 100 ms ;
  - spring → désactivé ;
  - parallax / slide → fade uniquement ;
  - logo breathe / micro-oscillations → désactivés ;
  - effets KWin non essentiels → désactivés.
- Le wizard First Start doit **toujours** respecter ce mode (overlay, tutoriels).

## 7. Fallback

| Contexte | Comportement |
|---|---|
| GPU indisponible / Qt software | animations opacity/scale simples ; durées réduites ×0,7 ; blur désactivé |
| Compositor absent / X11 basique | transitions réduites (opacity + slide léger) ; KWin fallback |
| Session faible | durées minimales, réduire complexité des animations (stagger supprimé) |
| Reduced motion | voir §6 |

## 8. Checklist de validation performance

- [ ] Surface animée mesurée en **60 fps** (panel, lanceur, wizard).
- [ ] Frame budget moyen ≤ 12 ms, p95 ≤ 16,7 ms (one-shot) ; dropped frames < 1 %.
- [ ] Animations QML sans repaint CPU : vérifié via profiling Qt Quick / VBlank / KWin.
- [ ] Caches de calques bornés (mémoire GPU).
- [ ] Reduced motion validé (préférence OS + override AOS).
- [ ] Fallback validé (software rendering, X11/basic KWin).
- [ ] Tests sur matériel faible (GPU intégré) — objectif : fluidité préservée.

## 9. Livrables associés (Phase GUI)

- `desktop/aos-shell/README-ANIMATIONS.md` — animations clés du shell.
- `desktop/first-start/README-ANIMATIONS.md` — animations du wizard.
- Squelettes QML : `desktop/aos-shell/components/widgets/README.md`,
  `desktop/first-start/components/wizard/README.md`.
- Backend d'animation AOS (squelette QML) : `desktop/aos-shell/qml/`, `desktop/first-start/qml/`
  (à créer côté KDE Agent / implémentation).

---

# Résumé Phase GUI — Étape 2 : Animations ultra-fluentes (AOS)

| Domaine | Décision |
|---|---|
| Backend UI animé | Qt Quick QML déclaratif (Animation / Transitions / Animator) |
| Backend fenêtres | KWin (effets Open/Close/Slide/Fade/MagicLamp) sous Wayland |
| GPU | RHI (OpenGL ES 3 / Vulkan) + KWin OpenGL/EGL ; fallback logiciel |
| Durées | 150–400 ms standard (micro ≤ 120 ms), spring custom pour feedback |
| Easings | OutCubic / InOutCubic / OutExpo / OutBack + spring (stiffness ≈ 170, damping ≈ 26) |
| Reduced motion | durées ≤ ~100 ms, motion supprimée, KWin allégé |
| Budget | 60 fps cible, frame ≤ 16,7 ms (cible ≤ 12 ms), dropped frames < 1 % |

**Prochaines étapes** : squelettes QML (widgets/launcher, wizard), puis intégration design →
implémentation dans les étapes Phase GUI suivantes.
