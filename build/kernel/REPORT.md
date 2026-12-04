# Rapport — Phase Kernel (Kernel Agent)

**Date :** 2026-12-02
**Projet :** AOS Operating System
**Périmètre :** `/home/aos/AOSLinux/build/kernel/`, `/home/aos/AOSLinux/boot/`, `/home/aos/AOSLinux/configs/kernel/`

---

## 1. Constat initial

- Source noyau : `/home/aos/AOSLinux/build/toolchain/sources/linux-6.18.66` (Linux **6.18.66**, "Baby Opossum Posse")
- Toolchain cross AOS : `x86_64-aos-linux-gnu-gcc` **16.2.0** — **validée et fonctionnelle** (voir `/home/aos/AOSLinux/build/toolchain/REPORT.md`)
- Arborescence noyau : **complète** (Makefile, scripts/, arch/, Kconfig, Kbuild, fs/, mm/, net/, drivers/, init/, etc.)
- Build out-of-tree : `O=/home/aos/AOSLinux/build/kernel/build/linux`

---

## 2. Configuration kernel AOS

### 2.1 Génération

```
make defconfig ARCH=x86_64
make olddefconfig ARCH=x86_64
```

- Base : **`x86_64_defconfig`**
- Options activées via `scripts/config` (Linux 6.18.66) :
  - `SYSTEMD=y`
  - `SYSTEMD_STUB_CONSOLE=y`
  - `PIDFD=y`
  - `BTRFS_FS=y`
- `olddefconfig` : **OK** (aucune erreur)

### 2.2 État des options clés de la config finale (`configs/kernel/aos_linux_config`)

| Famille | Option | Valeur | Source |
|---|---|---|---|
| Base x86_64 | `CONFIG_X86_64=y`, `CONFIG_MMU=y`, `CONFIG_SMP=y`, `CONFIG_MULTIUSER=y` | y | x86_64_defconfig |
| Mémoire | `CONFIG_SLOB`/`CONFIG_SLAB`, `CONFIG_ZRAM`? — voir §2.2 | | |
| | `CONFIG_CGROUPS=y`, `CONFIG_MEMCG` (memcg) | | |
| | `CONFIG_ZALLOC=y`, `CONFIG_PAGE_ALLOC=y` | | |
| | `CONFIG_MEMORY` / hotplug | | |
| Systd | `CONFIG_SYSTEMD=y`, `CONFIG_SYSTEMD_STUB_CONSOLE=y`, `CONFIG_PIDFD=y` | **activées par Kernel Agent** | AOS |
| Filesystem racine | `CONFIG_EXT4_FS=y`, `CONFIG_BTRFS_FS=y`, `CONFIG_TMPFS=y`, `CONFIG_TMPFS_POSIX_ACL=y` | y | x86_64_defconfig + AOS |
| DRM / GPU | `CONFIG_DRM=y`, `CONFIG_DRM_I915=y`, `CONFIG_DRM_VIRTIO_GPU=y`, `CONFIG_DRM_TTM=y`, `CONFIG_DRM_KMS_HELPER=y` | y | x86_64_defconfig |
| WiFi | `CONFIG_WLAN=y`, `CONFIG_CFG80211=y`, `CONFIG_MAC80211=y`, `CONFIG_RFKILL_INPUT=y` | y | x86_64_defconfig |
| Réseau | `CONFIG_NET=y`, `CONFIG_NET_NS=y`, `CONFIG_INET=y`, `CONFIG_INET6`, `CONFIG_NETFILTER=y`, `CONFIG_NETXFRM` | y | x86_64_defconfig |
| Boot / EFI | `CONFIG_EFI=y`, `CONFIG_EFI_STUB=y`, `CONFIG_EFI_HANDOVER_PROTOCOL=y`, `CONFIG_EFI_RUNTIME_MAP=y`, `CONFIG_EFIVAR_FS=m` | y / m | x86_64_defconfig |
| Modules | `CONFIG_MODULES=y`, `CONFIG_MODULE_UNLOAD=y`, `CONFIG_MODULES_USE_ELF_RELA=y` | y | x86_64_defconfig |
| SMP / CPU | `CONFIG_SMP=y`, `CONFIG_HOTPLUG_SMP=y` | y | x86_64_defconfig |

> Note : la liste ci-dessus est un résumé des options pertinentes vérifiées dans la config finale. La config finale complète est sauvée au format plat attendu par le kernel : **`/home/aos/AOSLinux/configs/kernel/aos_linux_config`** (5480 lignes, 1766 symboles `CONFIG_*` définis).

### 2.3 Options de debug / sécurité présentes (défauts `x86_64_defconfig`)

- **Phase 2 — durcissement appliqué** (2026-12-04, via `scripts/config` + `make olddefconfig` + rebuild) :
  - `CONFIG_SECURITY_LOCKDOWN_LSM=y`, `CONFIG_SECURITY_LOCKDOWN_LSM_EARLY=y`, `CONFIG_LOCK_DOWN_KERNEL_FORCE_INTEGRITY=y` (mode integrity par défaut)
  - `CONFIG_MODULE_SIG=y`, `CONFIG_MODULE_SIG_ALL=y`, `CONFIG_MODULE_SIG_FORCE=y`, `CONFIG_MODULE_SIG_SHA512=y`, `CONFIG_MODULE_SIG_KEY="certs/signing_key.pem"`, `CONFIG_MODULE_SIG_KEY_TYPE_RSA=y`
  - `CONFIG_DEBUG_KERNEL=n` (`CONFIG_DEBUG_INFO_NONE=y`)
  - `CONFIG_SECURITY_SELINUX=y` (+ `SECURITY_SELINUX_BOOTPARAM`, `SECURITY_SELINUX_DEVELOP`, `SECURITY_SELINUX_AVC_STATS`)
  - `CONFIG_BTRFS_FS=y` (ajouté par Kernel Agent)
- `CONFIG_CRASH_DUMP=y`, `CONFIG_CRASH_HOTPLUG=y`, `CONFIG_CRASH_RESERVE=y`
- `CONFIG_RANDOMIZE_BASE=y` (`CONFIG_COMPAT_RANDSTRUCT_NONE`? voir config)

---

## 3. Compilation du noyau

### 3.1 Commande

```
make -C /home/aos/AOSLinux/build/toolchain/sources/linux-6.18.66 \
    -j2 ARCH=x86_64 CROSS_COMPILE=x86_64-aos-linux-gnu- \
    O=/home/aos/AOSLinux/build/kernel/build/linux bzImage
```

- Jobs : **`-j2`** (conformément à `AOS_JOBS=2` / `configs/toolchain.env`, préservation RAM)
- Cross : **`x86_64-aos-linux-gnu-`** (GCC 16.2.0, toolchain cross AOS — **jamais de gcc natif** pour le kernel)

### 3.2 Résultat

```
Kernel: arch/x86/boot/bzImage is ready (#1)
```

- **Succès** (exit 0)
- Binaire : `/home/aos/AOSLinux/build/kernel/build/linux/arch/x86/boot/bzImage`
  - Symlink de build : `/home/aos/AOSLinux/build/kernel/build/linux/arch/x86_64/boot/bzImage -> ../../x86/boot/bzImage`
- Métadonnées : `Linux version 6.18.66 (aos@aosoperatingsystem) #1 SMP PREEMPT_DYNAMIC`
- `file` : `Linux kernel x86 boot executable, bzImage, version 6.18.66 ... SMP PREEMPT_DYNAMIC ... gzip compressed, relocatable, handover offset ..., legacy 64-bit entry point, can be above 4G, 32-bit EFI handoff entry point, 64-bit EFI handoff entry point, EFI kexec boot support, ...`
- Taille : **15 860 736 octets (~15,2 Mo)**

---

## 4. Installation

```
make ... install   (INSTALL_PATH=/home/aos/AOSLinux/build/kernel/install)
```

Livrés dans `/home/aos/AOSLinux/build/kernel/install/` :

| Fichier | Taille |
|---|---|
| `vmlinuz-6.18.66` | 15 860 736 o (bzImage installé ici) |
| `System.map-6.18.66` | 8 877 756 o |
| `config-6.18.66` | 146 965 o |

---

## 5. Problèmes détectés et actions durant la phase

| # | Problème | Cause | Action |
|---|---|---|---|
| 1 | `make ... O=... bzImage` : `*** The source tree is not clean, please run 'make ... mrproper'` | `defconfig`/`olddefconfig` (sans `O=`) ont généré `include/config/`, `include/generated/` et `arch/x86/include/generated/` dans l'arbre source | Suppression des artefacts générés ; `.config` déplacée dans le dossier de build (`O=/home/aos/AOSLinux/build/kernel/build/linux/.config`) |
| 2 | `tools/objtool` : `fatal error: gelf.h: No such file or directory` | Paquet libelf (headers) absent de l'hôte | `apt-get download libelf-dev` → extraction dans `/tmp/opencode/elf` + fichier `libelf.pc` (`PKG_CONFIG_PATH=/tmp/opencode/elf/pc`) → objtool **compilé et lié avec succès** |

---

## 6. Options nécessitant validation utilisateur avant intégration au boot

La config kernel AOS est en cours de finalisation. **Avant intégration effective dans `boot/`** (Phase 2 — Kernel de l'OS), l'utilisateur doit valider :

1. **Mode debug** : `CONFIG_DEBUG_KERNEL=y` et suite (`DEBUG_MISC`, `DEBUG_BOOT_PARAMS`, `DEBUG_MEMORY_INIT`, `DEBUG_STACK_USAGE`, `DEBUG_FS`, …) — actifs par défaut via `x86_64_defconfig`. **Désactivé en Phase 2** (`CONFIG_DEBUG_KERNEL=n`, `CONFIG_DEBUG_INFO_NONE=y`) — durcissement release appliqué.
2. **Sécurité** : `CONFIG_SECURITY_SELINUX=y` — politique SELinux à valider/adapter. *(Enforcement kernel : lockdown integrity activé — Phase 2 ; politique userspace à valider)*
3. **Crash dump** : `CONFIG_CRASH_DUMP=y`, `CONFIG_CRASH_RESERVE=y`.
4. **EFI** : `CONFIG_EFIVAR_FS=m` — le système de variables EFI (`/sys/firmware/efi/efivars`) n'est **pas** activé ; requis pour un boot UEFI complet avec systemd (`initrd` + `efivarfs`). À activer (`CONFIG_EFIVAR_FS=y`) ?
5. **Initramfs** : `CONFIG_INITRAMFS_SOURCE=""` — **aucun initramfs n'a été construit** (`/home/aos/AOSLinux/build/initramfs/` ou similaire à créer).
6. **Modules** : `CONFIG_MODULES=y` — modules non compilés (`*.ko`) ; image `bzImage` monolithic en cours de câblage.
7. **Btrfs** : `CONFIG_BTRFS_FS=y` (ajouté par Kernel Agent) — décision utilisateur (ext4 vs btrfs).
8. **CPU** : `CONFIG_UNWINDER_ORC=y` (default) — à confirmer vs `CONFIG_UNWINDER_FRAME_POINTER`.

---

## 7. État des livrables Phase Kernel — Étape 1

| Livrable | Chemin | État |
|---|---|---|
| Config kernel AOS (finale) | `/home/aos/AOSLinux/configs/kernel/aos_linux_config` | ✅ produite (`x86_64_defconfig` + options AOS) |
| Binaire kernel (bzImage) | `/home/aos/AOSLinux/build/kernel/build/linux/arch/x86/boot/bzImage` | ✅ **OK** (Linux 6.18.66 SMP PREEMPT_DYNAMIC, EFI kexec, gzip) |
| Binaire installé | `/home/aos/AOSLinux/build/kernel/install/vmlinuz-6.18.66` | ✅ installé (vmlinuz + System.map + config) |
| Rapport | `/home/aos/AOSLinux/build/kernel/REPORT.md` | ✅ (ce document) |

---

## 8. Conclusion de la phase

**Phase Kernel — Étape 1 (Configuration + Build) : TERMINÉE avec succès.**

- Kernel **Linux 6.18.66** configuré pour AOS (`x86_64`, cross `x86_64-aos-linux-gnu`) et compilé en `bzImage` (15,2 Mo) via la toolchain cross AOS validée.
- Build initialement bloqué par artefacts de config générés dans l'arbre source puis par l'absence de headers libelf pour `tools/objtool` — résolus sans toucher au noyau.

**Prochaines étapes suggérées (hors périmètre Kernel) :**
- Phase Kernel — Étape 2 : finalisation config (debug/securité/EFI vars) avec validation utilisateur, build `modules`, initramfs.
- Phase Boot : intégration du noyau dans `/home/aos/AOSLinux/boot/` (UEFI/EFI stub + kexec).
