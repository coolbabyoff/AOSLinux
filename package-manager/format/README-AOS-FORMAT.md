# AOS Package Format (`.aos`) — Spécification v0.1

> Document de spécification du format natif de paquet `.aos`
>
> Projet : AOS Operating System
> Responsable : Dev Agent (APM / développement du système)
> Statut : **Spécification v0.1** (fonds de format — Phase Dev APM, Étape 1)

## 1. Vue d'ensemble

Le format natif de paquet AOS s'exprime sous l'extension **`.aos`**.

Un paquet `.aos` est un artefact binaire autonome qui décrit :

1. Des **métadonnées** (package name, version, architecture, dépendances…).
2. Un **payload** (fichiers à installer sur le système).
3. Des **scripts** d'installation / de suppression (pré / post).
4. Une **signature** numérique (attestation de provenance, v0.1 : signature
   détachée — voir §6).

Le format `.aos` doit permettre une installation, une vérification, une
mise à jour et une suppression **sans dépendance externe** au gestionnaire de
paquets d'une distribution existante (indépendance AOS : pas de dpkg/rpm/apk).

## 2. Nommage des paquets

```
<name>_<version>_<arch>.aos
```

Exemples :

```
firefox_128.0.0_x86_64.aos
aos-first-start_1.2.0_x86_64.aos
```

- `<name>` : nom du paquet (snake_case, correspond à `Package`).
- `<version>` : version sémantique (ex. `128.0.0`).
- `<arch>` : architecture cible (ex. `x86_64`).

Les formats externes (`.deb`, `.rpm`, `.pkg.tar.zst`, `.apk`) seront acceptés
plus tard par l'adaptateur APM (§"Intégration des formats externes") ; ils ne
font pas partie du périmètre de la spécification v0.1.

## 3. Conteneur

Le fichier `.aos` est une **archive** dont le format de base est le tar
(`tar: ustar / GNU tar`), éventuellement compressée.

Compression minimale supportée en v0.1 :

| Compression | Contenu |
|---|---|
| `zstd` | paquets officiels AOS |
| `xz` | paquets source / bundles |
| `gzip` | compatibilité / test |

Les métadonnées et les scripts vivent à la **racine** de l'archive, sans
sous-répertoire dédié :

```
./control        # métadonnées du paquet (section 4)
./pre-install   # script (optionnel, section 5)
./post-install  # script (optionnel, section 5)
./pre-remove    # script (optionnel, section 5)
./post-remove   # script (optionnel, section 5)
./payload/       # fichiers à installer (section 4)
```

Exemple de vue d'ensemble d'une archive valide :

```
./control
./post-install
./payload/
./payload/usr/
./payload/usr/bin/
./payload/usr/bin/firefox
./payload/usr/share/
...
```

## 4. Métadonnées — fichier `control`

Le fichier `./control` est au format **RFC 822 / Debian-like** `clé: valeur`,
une clé par ligne, séparées par une ligne vide (terminaison `\n`).

Clés supportées en v0.1 :

| Clé | Obligatoire | Description |
|---|---|---|
| `Package` | oui | nom du paquet |
| `Version` | oui | version (ex. `128.0.0`) |
| `Release` | non | release (ex. `1`) |
| `Architecture` | oui | architecture cible |
| `Section` | non | section (ex. `web`) |
| `Priority` | non | priorité (ex. `optional`) |
| `Depends` | non | dépendances, format liste séparée par virgules (espaces tolérés), ex. `libgtk2 (>= 3.24)` |
| `Provides` | non | paquets fournis (liste, même syntaxe que `Depends`) |
| `Conflicts` | non | paquets en conflit (liste) |
| `Recommends` | non | recommandations (liste) |
| `Suggests` | non | suggestions (liste) |
| `Replaces` | non | paquets remplacés (liste) |
| `Breaks` | non | paquets cassés par cette version (liste) |
| `SHA256` | non | hash SHA-256 (hex, 64 caractères) du paquet (vérification rapide) |
| `Maintainer` | oui | responsable (ex. `AOS Team <aos@aos.local>`) |
| `License` | non | licence (ex. `GPL-3.0-or-later`) |
| `Description` | oui | description courte, puis texte multiligne (ligne suivante commençant par un espace) |

Exemple de `./control` :

```text
Package: firefox
Version: 128.0.0
Release: 1
Architecture: x86_64
Section: web
Priority: optional
Depends: libgtk2 (>= 3.24), libdbus-glib-1-2
Provides: web-browser
Conflicts: firefox-esr
Recommends: libpulse
Suggests: firefox-dev
Replaces:
Breaks:
SHA256: 9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08
Maintainer: AOS Team <aos@aos.local>
License: MPL-2.0
Description: Mozilla Firefox web browser.
 The standard browser for AOS.
```

## 5. Payload

Le répertoire `./payload/` contient les fichiers à installer.

Convention de chemins :

```
./payload/<absolute-system-path>
```

Exemple : `./payload/usr/bin/firefox` → installation réelle dans
`/usr/bin/firefox`.

En v0.1, l'installation se fait depuis une racine de test / staging ; la
cible finale sera la racine système (`/`) une fois le support de la résolution
de dépendances en place.

## 6. Scripts d'installation / suppression

Scripts shell (bash) optionnels, placés à la racine de l'archive :

| Script | Déclencheur |
|---|---|
| `./pre-install` | avant extraction / exécution des scripts |
| `./post-install` | après installation du payload |
| `./pre-remove` | avant suppression |
| `./post-remove` | après suppression |

Les scripts sont exécutés **via bash** avec :

- le répertoire de travail = racine d'installation (`./payload/`),
- variables d'environnement fournies : `AOS_PACKAGE_NAME`, `AOS_PACKAGE_VERSION`,
  `AOS_PACKAGE_ARCH`.

Ils ne doivent pas dépendre d'outils externes non inclus dans l'image AOS
(bash, coreutils, ...).

## 7. Signature

En v0.1, la signature est **détachée** :

```
firefox_128.0.0_x86_64.aos.asc
```

Format : signature ASCII-armored GPG (`gpg --detach-sign`) du paquet, produite
avec la clé de signature AOS (clé de confiance publique à publier via le
service AOS).

Vérification (fournie par le CLI APM — voir `apm verify`) :

```bash
gpg --verify firefox_128.0.0_x86_64.aos.asc firefox_128.0.0_x86_64.aos
```

## 8. Contraintes v0.1

- Un paquet `.aos` = archive tar (zstd/xz/gzip) + `./control` + scripts + `./payload/`.
- Pas de métadonnées distribuées séparées : tout est dans `./control`.
- Signature détachée uniquement (pas d'inclusion inline) en v0.1.
- Résolution de dépendances : version simple, sans algorithme complet en v0.1
  (Phase APM — Étape 2 prévue).

## 9. Exemple minimal

```
firefox_128.0.0_x86_64.aos
├── ./control
└── ./payload/
    └── usr/
        └── bin/
            └── firefox
```

Paquet sans payload (ex. extension / metadonnée) :

```
hello-aos_1.0.0_x86_64.aos
└── ./control
```
