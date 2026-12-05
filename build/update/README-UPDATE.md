# AOS — Conception du gestionnaire AOS Update (Phase 8 — Interface & First Start)

> Document de conception — Outil système AOS (gestion des mises à jour)
> Périmètre : `build/update/`, contrats avec APM / Control Center / First Start
> Statut : Phase de conception (design)

## 1. Objectif

Fournir au public AOS une expérience **simple et sécurisée** de mise à jour :
système, bibliothèques, applications — via CLI (`apm update`, `apm upgrade`) et
interface graphique (module **AOS Update** du AOS Control Center).

## 2. Positionnement

- **AOS Update** est le point d'entrée utilisateur ; la mécanique de fond est APM
  (`package-manager/apm/`, formats `.aos`, dépôts AOS — Phase 5).
- Séparation claire :
  - **AOS Update** : orchestration UX + validation des canaux (staging/beta/stable).
  - **APM** : résolution de dépendances, téléchargement, vérification signature, install/rollback.
- Sécurité : vérification de signature GPG des paquets (`apm verify`, T7), tests de
  staging avant promotion, journalisation (`journald` + rapport utilisateur).

## 3. Flux de mise à jour (Cible)

```
apm update/upgrade --stable
    → résolution dépendances (.aos / external adapters)
    → téléchargement + vérif signature
    → tests (staging) → validation utilisateur (Control Center / CLI)
    → install (systemd service AOS) → reboot / reload
```

## 4. Interfaces

| Canal | Destinataire | Priorité |
|---|---|---|
| CLI | Terminal AOS (Bash + GNU Coreutils, `apm update` / `apm upgrade`) | haute |
| GUI | Module **AOS Update** du AOS Control Center (QML, Qt6) | haute |
| Auto | Mises à jour de sécurité (canaux `stable-security`) — notifications (ANIM-04) | moyenne |
| Rollback | Retour sur version précédente (snapshots/log APM) | moyenne |

## 5. Contrats

- `control-center → update` : état global des mises à jour (module M5 — cf. `desktop/control-center/README-CONTROL-CENTER.md`).
- `first-start → update` : proposition d'installation d'applications de base (wizard étape 6).
- `shell → update` : raccourcis (panel/launcher) vers Update.
- `update → systemd(AOS)` : actions d'install via user/system units durcis.

## 6. Critères d'acceptation

- [ ] CLI `apm update/upgrade/verify` fonctionnelle (Phase APM Étape 2).
- [ ] Module GUI AOS Update fonctionnel (QML + backend).
- [ ] Canaux staging/beta/stable + politique de promotion.
- [ ] Rollback testé.

## 7. État

- [x] Conception AOS Update — ce document.
- [ ] Implémentation — Phase APM / Phase GUI fonctionnelle.

## 8. Conclusion

L'AOS Update est le pont « utilisateur final → paquets AOS ». Il s'appuie sur APM pour la
technique et sur le Control Center pour l'UX, afin de rester simple (« Linux Power.
Everyone Simplicity. ») tout en conservant la rigueur sécurité/supply chain (T7).
