# AOS - Conception des animations du First Start (wizard)

> Document de conception — Interface graphique AOS (GUI Agent)
> Périmètre : `desktop/first-start/`, animations du wizard 8 étapes (bienvenue → récapitulatif)
> Statut : Phase de conception (livrable Phase GUI — Étape 2 — « Animations ultra-fluentes »)

## 1. Vision

Le **AOS First Start** est un flux directionnel (8 étapes, toutes skippables). Ses animations
doivent accompagner la progression **sans jamais ralentir l'utilisateur** : transitions courtes,
douces, respectueuses du reduced motion, et **aucune animation bloquante** si une étape est skippée.

Philosophie : la motion guide, elle ne frictionne pas.

## 2. Principes directeurs

- Durées courtes (150–400 ms), easings cubic standards.
- Transitions directionnelles (slide + fade) uniquement si le sens est clair.
- Reduced motion : durées ≤ ~100 ms ou états statiques (wizard inclus).
- Skip : saut sans animation lourde (fade 100 ms max) — la progression reste immédiate.

## 3. Animations par étape

| Étape | Animation | Type | Durée | Easing | Motion réduite | Budget |
|---|---|---|---|---|---|---|
| 1 — Bienvenue | Logo breathe (scale léger) ; contenu fade-in au montage | QML | breathe 6 s / fade 300 | InOutCubic | breathe désactivé | overlay unique |
| 2 — Langues & clavier | Sélection item : highlight fade + scale | QML | 150 ms | OutCubic | highlight fade | liste |
| 3 — Accèsibilité | Changement d'option : aperçu live animé subtilement | QML | 150 ms | OutCubic | animation désactivée (état direct) | preview |
| 4 — Matériel | Progress bar probes : indeterminate (bounce) ; résultat carte fade+slide | QML | 300 ms / 250 | OutCubic / OutExpo | bounce → progress bar statique ? (ou durée réduite) | overlay |
| 5 — Tutoriels | Transition entre tutoriels : fade + slide | QML | 300 ms | InOutCubic | fade seul | stack tutoriels |
| 6 — Applications | Grille : apparition stagger légère au focus ; barre d'install progress | QML | 200–300 | OutCubic | stagger supprimé | grille |
| 7 — Compte | Validation : feedback bouton/fenêtre ; champ focus transitions | QML | 150–200 | OutCubic | transitions simplifiées | formulaire |
| 8 — Récapitulatif | Carte récap : fade + slide in | QML | 300 ms | OutCubic | fade seul | overlay |

### 3.1 Animations transversales (toutes étapes)

- **Entrée d'étape** : slide directionnelle (depuis l'avant/à côté selon `direction`) + fade.
- **Barre de progression** : largeur animée (width via transform/scale ou ItemAnimation), 250 ms.
- **Boutons Continuer / Retour** : feedback press/hover via micro-animations (80–120 ms).
- **Validation / erreur** : feedback léger (shake ou fade), 250 ms.

## 4. Transitions entre étapes

- Pattern : `direction` (−1 / +1) → slide+fade directionnel, durée **300 ms**, easing
  `InOutCubic`.
- Progress bar : animer `scaleX` ou largeur via `ItemAnimation`, easing `OutCubic`.
- **Skip** : saut direct vers l'étape suivante sans transition lourde (ou fade 100 ms).

## 5. Squelette QML — transition d'étape (conception)

```qml
import QtQuick 2.15

// Squelette conception — AOS First Start : transition directionnelle entre étapes.
// Cible : 300 ms, easing InOutCubic ; reduced motion : 100 ms / fade seul.

Item {
    id: stepNavigator

    // direction : -1 (arrivée depuis la gauche) | 0 (initiale) | +1 (depuis la droite)
    property int direction: 0
    property real enterProgress: 0   // 0 → 1 (facilité keyframes)

    // Phase 1 — entrée : slide directionnel + fade
    //   OpacityAnimation { target: content; property: "opacity"; duration: 300;
    //     easing.type: Easing.InOutCubic }
    //   NumberAnimation / TransformMath: translate selon direction (scale pour éviter layout)
    //
    // Phase 2 — sortie (au changement d'étape) : animation inverse via Transition
    //   ou Animation de sortie avant swap d'item.
}
```

## 6. Accessibilité & reduced motion (wizard)

- Toutes les animations ci-dessus sont remplacées par des variantes allégées (§ animation-techniques).
- Le wizard doit rester **utilisable au clavier** avec les mêmes états (animations non bloquantes).

## 7. Critères d'acceptation (Phase GUI — Étape 2, animations wizard)

- [ ] Animations par étape définies et dans les bornes 150–400 ms (micro ≤ 120 ms).
- [ ] Transitions directionnelles avec easing standard, durées 300 ms.
- [ ] Skip sans animation bloquante.
- [ ] Reduced motion respecté (wizard inclus).
- [ ] Aucune animation n'introduit de repaints CPU lourds (progress bar via transform).
