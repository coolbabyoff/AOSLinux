# AOS — Conception du gestionnaire AOS Toolkit (Phase 8 — Interface & First Start)

> Document de conception — Outil système AOS (outils avancés)
> Périmètre : `build/toolkit/`, contrats avec Control Center / First Start / Update
> Statut : Phase de conception (design)

## 1. Objectif

Fournir l'**espace d'outils avancés** AOS : accès aux opérations système complexes
non exposées au réglage utilisateur standard (kernel modules, partitions, journaux,
diagnostics, support).

## 2. Positionnement

- Le Toolkit est **hors du parcours utilisateur standard** : accessible via AOS Toolkit
  (CLI + raccourci shell) et via le mode « expert » du Control Center.
- Il ne duplique pas les réglages de base (Control Center) : il expose les opérations.

## 3. Domaines fonctionnels

| Domaine | Outil / commande | Priorité |
|---|---|---|
| Diagnostics | collecte logs (journald), dmesg, état matériel | haute |
| Kernel | chargement modules, blacklist, paramètres boot | haute |
| Disques | partitions, snapshots, nettoyage (btrfs) | moyenne |
| Sécurité avancée | vérification intégrité (IMA/lk), permissions | moyenne |
| Support | collecte de diagnostics utilisateur (logs + configs) | basse |

## 4. Contrats

- `control-center → toolkit` : entrée expert (deep-link mode expert).
- `shell → toolkit` : raccourci utilisateur (AOS Toolkit dans menu actions système).
- `update/first-start → toolkit` : diagnostics avant actions (rollback, recovery).

## 5. Critères d'acceptation

- [ ] CLI AOS Toolkit fonctionnelle (Bash + GNU Coreutils + outils système).
- [ ] Mode expert Control Center fonctionnel.
- [ ] Diagnostics remontés au support (T1–T7).

## 6. État

- [x] Conception AOS Toolkit — ce document.
- [ ] Implémentation — Phase fonctionnelle ultérieure.

## 7. Conclusion

Le Toolkit assure la **rigueur opérationnelle** d'AOS (expert) au-dessus de la simplicité
visiteur du Control Center, en conservant des contrats clairs avec les autres couches
(Update, First Start, Recovery).
