# AOS — First Start → Session graphique (Intégration interface)

> Date : 2026-12-04
> Projet : AOS Operating System
> Agent : Interface graphique (Phase 8)

## 1. Objectif

Définir le point d'intégration du **AOS First Start** (wizard onboarding) avec la
session graphique KDE Plasma « AOS » (Wayland) pour le passage
« premier boot → bureau prêt ».

## 2. Positionnement

- Le First Start s'exécute **au niveau utilisateur** (session graphique), avant
  ou pendant le démarrage de la session KDE.
- Il doit **jamais bloquer** le démarrage du bureau : étapes skippables,
  persistance immédiate, état rejouable.
- La session KDE est lancée par le compositor via la chaîne validée :
  `default.target → graphical.target → graphical-session.target → aos-desktop.service
  → /usr/bin/aos-kde-session → startplasma-wayland → KWin (Wayland)`.

## 3. Contrat First Start → Session

| Événement | Désignation | Comportement AOS |
|---|---|---|
| Fin du wizard (toutes étapes validées/skippées) | `first-start-completed` | Démarre la session KDE / notifie le shell |
| Abandon / reprise | état persistant | Reprise → wizard (rejouable) |
| Erreur critique wizard | `first-start-failed` | Continue vers la session (ne bloque pas) |

## 4. Intégration dans la session KDE

- Autostart : le profile Plasma « AOS » peut inclure l'entry First Start tant que
  `first-start` n'est pas marqué complet (persistance user).
- Le AOS Shell (KDE layer) consomme l'état `first-start-completed` pour basculer
  le menu / le panneau (badge d'onboarding, tutoriels).

## 5. Critères d'acceptation

- [ ] Premier boot : wizard → session KDE sans blocage.
- [ ] Wizard skippable → session démarrage direct.
- [ ] Rejouabilité en cas d'abandon.
- [ ] État persistant côté KDE session.

## 6. État

- [x] Conception First Start (`desktop/first-start/README-FIRST-START.md`)
- [x] Intégration First Start → session graphique (design, Phase 8)
- [ ] First Start opérationnel (build + tests) — phase fonctionnelle ultérieure.
