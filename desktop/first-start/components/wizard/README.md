# AOS First Start — Composant : Wizard

> Prototype de structure de composants — vide en Phase 1 (conception).
> Responsable : GUI Agent — périmètre `desktop/first-start/`.

## Squelette animation QML (Phase GUI — Étape 2)

Transition directionnelle entre étapes — cible **300 ms**, easing `Easing.InOutCubic`
; reduced motion : fade seul (~100 ms). Slide via transform, jamais layout.

```qml
import QtQuick 2.15

Item {
    id: stepNavigator
    property int direction: 0        // -1 | 0 | +1
    property real enterProgress: 0   // 0 → 1 (keyframes)

    // Phase 1 — entrée : OpacityAnimation (300 ms, InOutCubic) + slide via transform
    // Phase 2 — sortie : Animation inverse avant swap d'état (Transitions)
}
```

Spéc détaillée : `desktop/first-start/README-ANIMATIONS.md`.
