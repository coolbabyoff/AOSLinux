# AOS - Conception du First Start (AOS First Start)

> Document de conception — Interface graphique AOS (GUI Agent)
> Périmètre : `desktop/first-start/`
> Statut : Phase de conception (livrable Phase GUI — Étape 1)

## 1. Vision

**AOS First Start** est l'application de bienvenue affichée au tout premier
boot de l'installation AOS, avant la prise en main effective du bureau.

> **Objectif produit :** faire passer chaque nouvelle machine AOS de
> « premier boot » à « session productive » sans friction, tout en
> introduisant progressivement les concepts de la distribution.

> **Philosophie :** *Linux Power. Everyone Simplicity.*

Le wizard ne doit **jamais** bloquer l'installation ou la mise à jour du
système : toute étape est skippable, et les choix sont persistés
immédiatement (défaut conservateur en cas d'abandon).

## 2. Parcours utilisateur — Étapes du wizard

### 2.1. Vue d'ensemble du parcours

```
Bienvenue → Langues & clavier → Accèsibilité → Matériel (probe)
        → Tutoriels → Applications → Compte & nom d'utilisateur
        → Récapitulatif → (bureau prêt)
```

### 2.2. Spécification des étapes

| # | Étape | Objectif | Design UX attendu |
|---|---|---|---|
| 1 | **Bienvenue** | Présenter AOS (« Linux Power. Everyone Simplicity. »), logo AOS, version, courte valeur propositionnelle. | Écran plein écran, logo animé léger, « Continuer » / « Explorer plus tard ». |
| 2 | **Langues & clavier** | Sélection de la langue système (anglais + langues européennes supportées), clavier, fuseau horaire. | Liste à choix unique + recommandations contextuelles ; bouton « Définir plus de langues » vers Control Center. |
| 3 | **Accèsibilité** | Taille de police, contraste, lecteur d'écran, navigation au clavier, raccourcis personnalisés. | Paramètres avec aperçu live, catégories (vue, son, clavier, lecture). |
| 4 | **Matériel & périphériques** | Hardware probe : GPU, écran, touchpads, Wi‑Fi/BT, audio, ports, imprimante. | Progression visuelle des probes, résultat avec suggestion de drivers (AOS Driver Manager), option « Rien à signaler ». |
| 5 | **Tutoriels** | Introduction au desktop AOS (parcours guidé). | Tutoriels sous forme de séquences pas-à-pas, skippables. |
| 6 | **Applications** | Fast application install : propositions d'applications de base, multi-sélection, installation via APM. | Grille d'applications avec icônes, cases à cocher, barre d'installation. |
| 7 | **Compte & profil** | Nom d'utilisateur, mot de passe, nom d'affichage. | Champ unique, validation, option « Utiliser un compte invité ». |
| 8 | **Récapitulatif & fin** | Récap des choix, accès rapide aux outils AOS (Update, Control Center). | Récapitulatif lisible, actions de rétro-compat (ne pas proposer l'étape suivante). |

### 2.3. Règles de conception du wizard

- **Progression douce** : une étape à la fois, barre de progression discrète (pas de jauge punitive).
- **Skip explicite** : chaque étape propose « Passer cette étape ».
- **Persistance immédiate** : tout choix sauvé au passage (fichier user config / où applicable).
- **Rejouable** : accès aux tutoriels plus tard via AOS Toolkit / Control Center.
- **Non bloquant** : un wizard parti en cours de route ne doit pas corrompre la session.

## 3. Contenu des tutoriels

| Tutoriel | Sujet | Niveau | Durée estimée |
|---|---|---|---|
| T1 | « Bienvenue sur AOS » | Débutant | 2 min |
| T2 | « Découvrir le bureau KDE Plasma d'AOS » | Débutant | 3 min |
| T3 | « Organiser les fenêtres » | Débutant → intermédiaire | 2 min |
| T4 | « Ajouter et lancer une application » (APM) | Débutant | 2 min |
| T5 | « Utiliser le terminal » | Débutant | 3 min |
| T6 | « Raccourcis clavier de base » | Débutant | 2 min |
| T7 | « Mises à jour et maintenance » | Intermédiaire | 2 min |

Caractéristiques des tutoriels :

- Contenu **pas-à-pas** avec cibles visuelles (annoté screenshot).
- Vérification de progression légère (ex : « Félicitations, tu as terminé »).
- Support multilingue des tutoriels (cohérent avec AOS Language Manager).
- Mode « voix / sous-titres » pour accessibilité.

## 4. Parcours onboarding

- Démarre automatiquement au premier boot si `first-start` est actif.
- Déclenché manuellement via AOS Control Center → « Premier démarrage ».
- Déclenche un état « onboarding » dans le shell AOS (accueil, hints contextuels).

## 5. Gestion accessibilité & langues

- **Langues** : anglais (défaut système) + langues européennes listées ; installation des locales via AOS Language Manager ; propagation au shell (KDE locale), tutoriels, docs.
- **Accessibilité** : refonte des libellés et des tutoriels en accessibilité ; contraste, taille de police, raccourcis.

## 6. Hardware probe

- Probes : GPU/driver, résolution & taux de rafraîchissement, écran, touchpads, Wi‑Fi, Bluetooth, audio, imprimante réseau.
- Résultats consommés par le AOS Driver Manager et l'AOS Control Center.
- Persistance dans un profil matériel AOS (format à définir, ex. JSON utilisateur).

## 7. Interfaces techniques prévues

- Application Qt/KDE (librairies KDE Frameworks / Kirigami ou Qt native) en tant qu'**application standalone**, lancée en session Wayland KDE Plasma, coordonnée via D-Bus avec le shell.
- Repos de tutoriels versionnés (contenu local au système + communauté).

## 8. Critères d'acceptation (Phase GUI)

- [ ] Wizard complet des 8 étapes fonctionnel en draft design.
- [ ] Étapes skippables, persistance validée.
- [ ] Tutoriels T1–T7 rédigés et localisables.
- [ ] Hardware probe documenté avec rôles des outils AOS.
- [ ] Accessibilité et langues couvertes.
- [ ] Animations du wizard définies et validées (spéc : `desktop/first-start/README-ANIMATIONS.md`, backend : `desktop/ANIMATION-TECHNIQUES.md`, Phase GUI — Étape 2).
