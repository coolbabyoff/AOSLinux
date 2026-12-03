# AOS Package Repositories — Architecture

> Document d'architecture des dépôts de paquets AOS
>
> Projet : AOS Operating System
> Responsable : Dev Agent (APM / développement du système)
> Statut : **v0.1 — spécifications et fondations**

## 1. Principes

- Un dépôt AOS est une collection de paquets `.aos` accompagnée d'index.
- Les dépôts sont signés (GPG) — vérification via APM.
- Les dépôts sont versionnés par suite (`stable`, `testing`, `edge`).

## 2. Arborescence type d'un dépôt

```
repositories/
└── <repo-name>/
    └── dists/
        └── stable/
            └── main/
                └── binary-x86_64/
                    ├── Packages          # index texte des paquets
                    ├── Packages.gz        # index compressé
                    ├── Contents            # fichiers fournis par paquet
                    └── Release             # métadonnées de release
```

Références de chemins typiques :

| Élément | Chemin |
|---|---|
| Index des paquets | `<repo>/dists/stable/main/binary-x86_64/Packages` |
| Release file | `<repo>/dists/stable/Release` |
| Paquets (pool) | `<repo>/pool/main/<source>/<name>/<name>_<version>_<arch>.aos` |
| Signature Release | `<repo>/dists/stable/Release.gpg` |
| Signature InRelease | `<repo>/dists/stable/InRelease` |

### 2.1 Fichier `Packages`

Format texte RFC 822-like, un paquet par bloc de champs, séparés par une ligne
vide :

```text
Package: firefox
Version: 128.0.0
Architecture: x86_64
Section: web
Priority: optional
Depends: libgtk2 (>= 3.24)
Provides: web-browser
Conflicts: firefox-esr
Maintainer: AOS Team <aos@aos.local>
Description: Mozilla Firefox web browser.
 The standard browser for AOS.
```

## 3. Dépôt local / dépôt distant

### 3.1 Dépôt local (v0.1)

```
/var/lib/aos/repos/main/
└── dists/
    └── stable/
        └── main/
            └── binary-x86_64/
                ├── Packages
                └── pool/
                    └── ...
```

### 3.2 Configuration des dépôts

Fichiers de configuration texte, un dépôt par ligne :

```text
# /etc/apm/repos.conf
deb [signed-by=/etc/apm/keys/aos-release-key.asc] https://aos.local/repos/stable/ stable main
```

Format envisagé (compatible apt-like) — v0.2.

## 4. Publication (workflow v0.1 → v0.2)

1. Construction du paquet `.aos` (`package-manager/format/`).
2. Génération de l'index `Packages` (`apt-ftparchive`-like, script APM dédié).
3. Génération des fichiers `Release`, signatures GPG.
4. Publication du dépôt.

## 5. Rôles dans APM (cohérence avec le CLI)

| Composant APM | Responsabilité | Étape |
|---|---|---|
| CLI `apm` | `search`, `info`, `list` en v0.1 ; install/update/upgrade en v0.2 | v0.1 |
| Format `.aos` | Structure archive + `control` + scripts + signature | v0.1 |
| Dépôts AOS | Index `Packages`, Release, signatures | v0.1 (design) |

## 6. Contraintes v0.1

- Un seul dépôt `stable/main/binary-x86_64` documenté.
- Index `Packages` texte brut (compressé `Packages.gz` prévu).
- Signature GPG (détachée + InRelease) prévue, vérification via `apm verify`.
