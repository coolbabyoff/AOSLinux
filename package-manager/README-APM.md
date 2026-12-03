# AOS Package Manager (APM) — Conception v0.1

> Document de conception du gestionnaire de paquets AOS (APM)
>
> Projet : AOS Operating System
> Responsable : Dev Agent (APM / développement du système)
> Statut : **v0.1 — spécifications et fondations**

## 1. Objectif

APM est le gestionnaire de paquets natif d'AOS : installation, suppression,
mise à jour, upgrade, recherche, résolution de dépendances, gestion de dépôts
et vérification de signature.

Indépendance AOS : APM ne repose pas sur les gestionnaires de paquets
(`apt`, `dpkg`, `rpm`, `apk`, ...) d'une distribution existante. Les formats
externes (`.deb`, `.rpm`, `.pkg.tar.zst`, `.apk`) et les systèmes d'empaquetage
alternatifs (Appimage, Flatpak, Snap) seront gérés plus tard via des adaptateurs.

## 2. CLI v0.1

### 2.1 Commandes implémentées (v0.1)

| Commande | Description | Statut |
|---|---|---|
| `apm --help` / `apm help` / `apm -h` | Aide, usage complet | ✅ v0.1 |
| `apm --version` / `apm -v` | Version du CLI | ✅ v0.1 |
| `apm search <pattern> [--dir <dir>]` | Recherche dans un répertoire de paquets | ✅ v0.1 |
| `apm info <package>` | Infos sur un paquet (installé ou dans le répertoire) | ✅ v0.1 |
| `apm list` | Liste les paquets installés (état) | ✅ v0.1 |

Commandes prévues en v0.2 (Phase APM — Étape 2) :

| Commande | Description |
|---|---|
| `apm install <pkg>` | Installation depuis dépôt ou fichier `./<name>.aos` |
| `apm remove <pkg>` | Suppression |
| `apm update` | Mise à jour des dépôts |
| `apm upgrade` | Upgrade des paquets installés |
| `apm verify <pkg>` | Vérification de signature |

### 2.2 Usage attendu (README AOS)

```bash
apm install firefox
apm remove firefox
apm update
apm upgrade
apm search chromium
apm install ./application.aos
```

> Note : pour l'instant, `install`, `remove`, `update`, `upgrade` et `verify`
> ne sont pas encore implémentés (hors périmètre v0.1). Le CLI v0.1 se concentre
> sur l'aide, la recherche, l'information et la liste, avec les helpers de base.

### 2.3 Options v0.1

```
apm [--help] [--version] <command> [args]

Options:
  --dir <dir>    Répertoire de paquets (défaut: /var/lib/aos/packages)
  -h, --help     Aide
  -v, --version  Version

Environnement:
  APM_PACKAGES_DIR   Répertoire de paquets par défaut
  APM_STATE_FILE     Fichier d'état des paquets installés
                     (défaut: /var/lib/aos/installed)
```

## 3. Architecture interne (v0.1)

Le CLI est une **seule script Bash 5** autonome : `package-manager/apm/apm`.

- Aucune dépendance externe au runtime AOS : bash + outils de base du système
  (coreutils, tar pour la lecture des archives `.aos`).
- Pas d'appel vers `apt`, `dpkg`, `pacman`, `dnf`, `zypper`.
- Fonctions internes :
  - `usage`, `control_get`, gestion de la commande (`cmd_*`).
  - Lecture des métadonnées depuis `./control` d'une archive `.aos`
    (`tar -xzOf <file> ./control`).
  - Recherche textuelle sur nom / description.

## 4. Flux de résolution de dépendances (design v0.1 → v0.2)

En v0.1, la résolution de dépendances est **simplifiée** :

1. Lecture des métadonnées `Depends` d'un paquet candidat.
2. Vérification de l'état d'installation (`APM_STATE_FILE`).
3. En v0.2 : algorithme complet de résolution (trie topologique / backtracking),
   avec gestion des versions (`>=`, `<<`, etc.).

Flux prévu pour `apm install <pkg>` (v0.2) :

```
candidat
   → vérifier conflits / provides
   → résoudre dépendances récursivement (ordre topologique)
   → exécuter ./pre-install, installer payload, exécuter ./post-install
   → enregistrer dans l'état (APM_STATE_FILE)
```

## 5. États et stockage

- Répertoire de paquets : `/var/lib/aos/packages` (ou `--dir`).
- État d'installation : `/var/lib/aos/installed` (fichiers lus ligne par ligne
  sous la forme `<name> <version>`).

## 6. Sécurité

- Vérification de signature des paquets (`gpg`, clé AOS) via `apm verify <pkg>`
  — prévue en v0.2, spécification §7 du format.
- Les scripts pré/post install sont exécutés via bash uniquement.

## 7. Tests

Suite de tests Bash : `package-manager/apm/tests/test_apm.sh`

```bash
bash package-manager/apm/tests/test_apm.sh
```
