# AOS - Conception de l'AOS Control Center (Centre de configuration graphique)

> Document de conception — Interface graphique AOS (GUI Agent)
> Périmètre : `desktop/control-center/`, contrats avec Shell / First Start / Update / Driver / Language
> Statut : Phase de conception (livrable Phase GUI — Étape 2)

## 1. Objectif

L'**AOS Control Center** est l'unique point d'entrée **graphique** de la
configuration système AOS : accès aux paramètres de base (affichage, réseau,
sécurité, confidentialité, mise à jour, périphériques, accessibilité, langue).

Il est le **hub de configuration** au-dessus des couches spécialisées :

- AOS Shell → personnalisation visuelle (thème, panneau, lanceur).
- AOS First Start → onboarding / comptes / accès rapides.
- AOS Update → mises à jour système et applications.
- AOS Driver Manager → détection périphériques / drivers.
- AOS Language Manager → langues & localisations.
- KDE System Settings → paramètres avancés Plasma (via AOS Shell).

## 2. Positionnement

- L'utilisateur final n'a **pas besoin de toucher** KDE System Settings,
  `systemd` ou `nftables` directement.
- Le Control Center **agrège** les modules spécialisés via D-Bus / interfaces
  système AOS, sans dupliquer la logique métier.
- Toute action sensible (désactivation firewall, chiffrement LUKS, nettoyage
  disque, suppression de compte) passe par un **flux de confirmation /
  journalisation** (audit T1–T7, `security/README-SECURITY.md`).

## 3. Modules du Control Center

| Module | Sujet | Source de données | Priorité UX |
|---|---|---|---|
| M1 | **Général / Affichage** | KDE Display (DRM/KMS, résolution, scale, refresh, HDR) | haute |
| M2 | **Personnalisation** | AOS Shell (thème, panneau, lanceur, wallpaper) + KDE System Settings | haute |
| M3 | **Réseau** | networkd / NetworkManager state, nftables firewall (`build/security/aos-firewall.nftables`) | haute |
| M4 | **Sécurité & Confidentialité** | LUKS, verrouillage, firewall, privacy (historique, permissions apps) | haute |
| M5 | **Mises à jour** | AOS Update / APM (`package-manager/apm`) | moyenne |
| M6 | **Périphériques & drivers** | AOS Driver Manager / hardware-probe (First Start) | moyenne |
| M7 | **Accessibilité & Langue** | AOS Language Manager, accessibilité KDE (lecteur, police, contraste) | moyenne |
| M8 | **Récupération & outils** | AOS Toolkit / AOS Recovery | basse |

## 4. Architecture des couches

```
AOS Control Center (Qt Quick / QML — session KDE Plasma Wayland)
    │
    ├── D-Bus user bus : org.kde.* , org.aos.*
    ├── systemd user units (org.freedesktop.systemd1)
    └── fichiers d'état AOS (XDG, /var/lib/aos/...)

Consommateur : AOS First Start, AOS Shell, AOS Update, AOS Driver Manager,
              AOS Language Manager, AOS Toolkit.
```

- Le Control Center s'exécute **dans la session KDE Plasma « AOS »** (Wayland)
  via le compositor KWin — pas en root.
- Les actions système (firewall, services, paquets) sont déclenchées via
  **systemd user units** / bus, jamais via des privilèges root UI.
- Rendu : Qt Quick / QML (dépend Qt6 — cf. `build/kde/PLASMA-IMPLEMENTATION.md`).

## 5. Flux de conception UX

1. Vue d'ensemble : cartes par module + état (OK / attention / action).
2. Navigation par catégories (Général, Personnalisation, Réseau, Sécurité,
   Mises à jour, Périphériques, Accessibilité, Langue, Récupération).
3. Chaque module ouvre un sous-écran avec paramètres + actions immédiates.
4. Actions sensibles : résumé → confirmation → exécution → journal (audit).

## 6. Contrats inter-couches

| Contrat | De → Vers | Usage |
|---|---|---|
| First Start → Control Center | First Start → CC (liens, raccourcis « Définir plus de langues ») | onboarding |
| Shell → Control Center | Shell (panneau/launcher) → CC (raccourcis clavier) | personnalisation avancée |
| Update → Control Center | AOS Update → CC (état global de mise à jour) | tableau de bord |
| Driver Manager → Control Center | Driver Manager → CC (actions drivers détectés) | hardware-probe |
| Language Manager → Control Center | Language Manager → CC (langue sélectionnée) | UI i18n |
| Control Center → KDE System Settings | CC → KDE (deep-link settings module) | paramètres avancés |

## 7. Livrables Phase GUI associés

- `desktop/control-center/README-CONTROL-CENTER.md` (ce document).
- Composant QML à venir (`desktop/control-center/declarative/`).
- Intégration First Start (`desktop/first-start/FIRST-START-INTEGRATION.md`).

## 8. Critères d'acceptation (Phase GUI)

- [ ] Maquette/conception des modules validée.
- [ ] Navigation catégories + sous-écrans implémentée (QML, Qt6).
- [ ] Actions réseau (firewall) réversibles via CC.
- [ ] Journalisation des actions sensibles.
- [ ] Intégration avec First Start / Update / Driver / Language (contrats).

## 9. État

- [x] Conception Control Center (Phase GUI — Étape 2) — ce document.
- [ ] Implémentation QML + intégration runtime — phase fonctionnelle ultérieure
      (build Qt6 + compositor KDE — cf. `build/kde/PLASMA-IMPLEMENTATION.md`).

## 10. Conclusion

Le Control Center est la brique interface **centrale** du desktop AOS : il
fait le pont entre l'expérience utilisateur (Shell, First Start, wizards) et les
outils système spécialisés (Update, Driver, Language, Security, Network).
Il est conçu pour être **le** configurateur officiel AOS, avec fallback vers les
paramètres KDE pour la personnalisation avancée.
