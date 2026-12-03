# AOS - Conception de l'AOS Shell (personnalisation KDE Plasma)

> Document de conception — Interface graphique AOS (GUI Agent)
> Périmètre : `desktop/aos-shell/`
> Statut : Phase de conception (livrable Phase GUI — Étape 1)

## 1. Vision

L'**AOS Shell** est la couche de personnalisation visuelle et de composition
de l'interface graphique AOS **au-dessus de KDE Plasma**. KDE Plasma reste le
gestionnaire de fenêtres/compositor ; l'AOS Shell apporte l'identité visuelle
AOS, le menu système, les widgets de base et l'expérience d'accueil.

> **Positionnement :** AOS ne réinvente pas Plasma — AOS *décore* Plasma avec une
> identité propre, tout en laissant la personnalisation avancée accessible via
> KDE System Settings.

## 2. Identité visuelle AOS

### 2.1. Nom du système et slogan

- Nom produit : **AOS Operating System** (marque : AOS).
- Slogan : **« Linux Power. Everyone Simplicity. »**
- Version produit : version AOS du système.

### 2.2. Palette de couleurs AOS

Couleur primaire issue du logo AOS : **bleu `#172B8C`**.

| Rôle | Couleur | Usage |
|---|---|---|
| Couleur primaire (AOS blue) | `#172B8C` | Applications principales, actions clés, logo |
| Variante sombre / profondeur | dégradé vers `#1D99F3`-ish selon scale | accents |
| Couleur d'accent | bleu clair / ciel | notifications, états actifs |
| Fond de bureau (dark) | bleu très sombre / ardoise | arrière-plan |
| Surface / panneau | bleu nuit translucide | panneaux, dock |

### 2.3. Logo et ressources

- Logo AOS : `AOSLOGO.png` (non modifiable sans validation utilisateur — cf. interdits docs).
- Ressources dérivées : mises à l'échelle du logo, icônes AOS, illustration onboarding.

### 2.4. Typographie et style

- Police système KDE + police AOS (interchangeable via paramètres).
- Style : arrondi, espacement généreux, « modern » (Plasma Breeze-like mais
  recolorée). Aucun nappe de couleurs générique non contrôlée par AOS.

## 3. Composants du shell

### 3.1. Menu / lanceur

- Lanceur AOS : grille d'applications + recherche, inspiré du style d'accueil AOS.
- Menu contextuel clic droit / bouton Start : applications récentes, raccourcis,
  actions système (contrôle, mise à jour).

### 3.2. Barre des tâches (panel)

- Tâches en cours, fenêtres groupées, notifications.
- Zone système : zone de notification, minuteur/horloge, quick settings.

### 3.3. Widgets de base AOS

- Widget « AOS Overview » / dock d'applications.
- Widget indicateur de batterie / réseau / son intégrés (style AOS).
- Widget horloge + calendrier.

### 3.4. Écrans de verrouillage & connexion

- Écran de verrouillage et écran de connexion AOS : fond dérivé du logo, typographie AOS.

## 4. Thèmes

- Thème par défaut : **AOS Light / AOS Dark** (plasma-org.kde.org look-and-feel).
- Personnalisation utilisateur : laisser KDE Plasma permettre d'overrider, mais
  défaut AOS doit être soigné et cohérent.
- Persistance : fichiers de configuration Plasma (`~/.config/plasma-org.kde.*`).

## 5. Personnalisation UX

- Shell par défaut minimaliste : lanceur + tâches + tray.
- Possibilité de bascule vers mode « avancé » via AOS Toolkit pour experts.
- Accessibilité intégrée (contraste, taille, raccourcis).

## 6. Spécifications techniques prévues

- Applets Plasma (QML) nommés `aos-*` dans `build/kde/` + thèmes.
- Look-and-feel AOS : couleurs, fonts, wallpaper, widgets.
- Intégration Wayland : applets compat Wayland (plasma-desktop).

## 7. Critères d'acceptation (Phase GUI)

- [ ] Palette AOS (#172B8C) implémentée dans le thème Plasma.
- [ ] Menu lanceur AOS + panel définis.
- [ ] Écrans verrou/connexion AOS.
- [ ] Light/dark AOS validés.
- [ ] Personnalisation avancée KDE laissée accessible.
- [ ] Animations AOS ultra-fluentes validées (spéc : `desktop/aos-shell/README-ANIMATIONS.md`, backend : `desktop/ANIMATION-TECHNIQUES.md`, Phase GUI — Étape 2).
