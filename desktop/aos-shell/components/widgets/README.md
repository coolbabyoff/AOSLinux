# AOS Shell — Composant : Widgets

> Prototype de structure de composants — vide en Phase 1 (conception).
> Responsable : GUI Agent — périmètre `desktop/aos-shell/`.

## Squelette animation QML (Phase GUI — Étape 2)

Lancement / fermeture du lanceur AOS (ANIM-01) — overlay fade + scale, origin centré,
stagger des tuiles enchaînant fade + scale (startDelay séquentiel).

```qml
import QtQuick 2.15

Item {
    // Open : OpacityAnimation (220 ms, OutCubic) + ScaleAnimation (0.94 → 1)
    // Close : animation inverse (easing InCubic)
    // Tiles : SequentialAnimationGroup / startDelay stagger
}
```

Spéc détaillée : `desktop/aos-shell/README-ANIMATIONS.md`.
