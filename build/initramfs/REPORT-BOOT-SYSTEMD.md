# Boot Report — systemd (initramfs → PID1 → mount API → default.target)

**Agent** : Boot Agent (AOS Linux)
**Date** : 2026-12-03
**Target** : AOS Linux, branch `main`, kernel AOS 6.18.66 + systemd 262.2 (cross)

---

## 1. Mission

1. Diagnostiquer et corriger : `Failed to mount early API filesystems` /
   `Failed to mangle mount options ...: Operation not supported`.
2. Objectif : boot systemd complet (initramfs → systemd PID1 → mount API → target default).
3. Re-tester dans QEMU avec le kernel AOS + initramfs corrigé.
4. Livrable : ce rapport + état final.

---

## 2. État initial (symptômes observés)

Boot QEMU (kernel AOS 6.18.66 bzImage + `/tmp/opencode/initramfs-systemd.cpio.gz`) :

```
[    2.66xxx] Run /init as init process
systemd[1]: Failed to mangle mount options mode=01777: Operation not supported
systemd[1]: Failed to mangle mount options nsdelegate,memory_recursiveprot,memory_hugetlb_accounting: Operation not supported
[!!!!!!] Failed to mount API filesystems.
systemd[1]: Freezing execution.
```

Variantes observées sur les boots précédents :

- `systemd: error while loading shared libraries: libsystemd-core-262.so: cannot open shared object file` (boots intermédiaires, depuis le premier exec du PID1 via l'init statique).
- `systemd[1]: Failed to mangle mount options mode=0755,size=4m: Operation not supported` (boot intermédiaire).
- `systemd[1]: Failed to allocate manager object: No such file or directory` (après résolution du mount).

---

## 3. Diagnostic — racine cause

### 3.1 Cause racine : systemd 262.2 cross-build **sans libmount**

Dans le build systemd (`/tmp/opencode/systemd-build`, source
`/home/aos/AOSLinux/build/toolchain/sources/systemd-262.2`, version 262.2) :

- `meson-logs/meson-log.txt` :
  ```
  Run-time dependency mount found: NO  (tried pkg-config and cmake)
  ```
- `meson-build/config.h` :
  ```c
  #define HAVE_LIBMOUNT 0
  ```

Ainsi, dans `src/shared/mount-util.c` (systemd v262.2) :

```c
#if HAVE_LIBMOUNT
        ... libmount-based option parsing (mnt_get_builtin_optmap) ...
#else
        return log_debug_errno(SYNTHETIC_ERRNO(EOPNOTSUPP), "libmount support not compiled in");
#endif
```

et dans `mount_verbose_full()` :

```c
r = mount_option_mangle(options, flags, &f, &o);
if (r < 0)
        return log_full_errno(error_log_level, r,
                              "Failed to mangle mount options %s: %m",
                              strempty(options));
```

→ Avec `HAVE_LIBMOUNT 0`, **toute tentative de montage** échoue immédiatement avec
`-EOPNOTSUPP` (`Operation not supported`) *avant même d'appeler le syscall mount*.
C'est exactement le message `Failed to mangle mount options ...: Operation not supported`
observé dans le QEMU.

Conséquence : `mount_setup_early()` / `mount_setup()` dans `src/core/main.c` échoue →
`error_message = "Failed to mount early API filesystems"` → `goto finish` →
`Freezing execution.`

### 3.2 Pourquoi libmount n'était pas détecté

Le paquet `libmount-dev` (fournissant `libmount.pc` + `libmount/libmount.h`) n'était pas
installé dans l'environnement de build ; seul le runtime `libmount1` était présent.
`pkg-config` ne trouvait donc pas le module `mount`, et le feature `libmount` était passé en
`auto` → `disabled`.

---

## 4. Correctifs appliqués

### 4.1 Rebuild systemd avec libmount

1. Téléchargement/extraction du paquet Debian `libmount-dev` (version `2.41.3-3ubuntu2.4`) :
   `/tmp/opencode/libmount-dev/usr/{include/libmount,lib/x86_64-linux-gnu/pkgconfig}`.
2. Création d'un fichier de pkg-config minimal :
   `/tmp/opencode/pkgconfig/mount.pc` (`Name: mount`, `Version: 2.41.3`,
   `Cflags: -I${includedir}/libmount`, `Libs: -L${libdir} -lmount`).
3. Reconfigure du build existant (sans rebuild complet) :
   ```
   cd /tmp/opencode
   PKG_CONFIG=/usr/bin/pkg-config PKG_CONFIG_PATH=/tmp/opencode/pkgconfig PKG_CONFIG_LIBDIR=/tmp/opencode/pkgconfig \
     meson setup --reconfigure /tmp/opencode/systemd-build /home/aos/AOSLinux/build/toolchain/sources/systemd-262.2
   ```
   (après avoir fait `meson configure -Dlibmount=enabled` dans le build dir).
4. Vérification : `config.h` → `#define HAVE_LIBMOUNT 1`.
5. Rebuild : `ninja -j2` dans `/tmp/opencode/systemd-build` (1479 targets, OK).
6. `meson install` (prefix `/home/aos/AOSLinux/build/systemd/install`).

### 4.2 Rebuild initramfs systemd avec les nouvelles libs

Arbre d'initramfs utilisé pour les tests : `/tmp/opencode/initstage2` (exec `/init` statique
→ execve `/lib/systemd/systemd` avec `LD_LIBRARY_PATH=/lib/x86_64-linux-gnu`).

- Copie des binaires/libs systemd fraîchement build :
  - `/tmp/opencode/initstage2/lib/systemd/systemd` (systemd 262.2, build 12:5x)
  - `/tmp/opencode/initstage2/lib/systemd/systemd-journald`
  - `/tmp/opencode/initstage2/lib/x86_64-linux-gnu/libsystemd*.so*`
- Ajout des libs runtime nécessaires au dlopen de libmount :
  - `libmount.so.1` (+ dépendances `libblkid.so.1`, `libselinux.so.1`, `libpcre2-8.so.0`) dans
    `/tmp/opencode/initstage2/lib/x86_64-linux-gnu/`.
- Ajout du binaire `systemd-executor` (requis par le manager PID1) :
  - chemin attendu : `/home/aos/AOSLinux/build/systemd/install/lib/systemd/systemd-executor`
    → `/tmp/opencode/initstage2/home/aos/AOSLinux/build/systemd/install/lib/systemd/systemd-executor`.
- Régénération de l'archive initramfs (format newc) + gzip :
  ```
  cd /tmp/opencode/initstage2 && find . -mindepth 1 -print | cpio -o -H newc | gzip -9 > /tmp/opencode/initramfs-systemd.cpio.gz
  ```
- Copie de référence : `/home/aos/AOSLinux/build/initramfs/initramfs-systemd.cpio.gz`
  (md5 identique : `cfb1ca8717c2a3aa1826559437aca2c6`, taille 13459246 bytes).

---

## 5. Résultats des tests QEMU (kernel AOS 6.18.66 + initramfs corrigé)

### 5.1 Boot final (initramfs corrigé, avec libmount + systemd-executor)

```
timeout 120 qemu-system-x86_64 -kernel /home/aos/AOSLinux/build/kernel/build/linux/arch/x86/boot/bzImage \
  -initrd /tmp/opencode/initramfs-systemd.cpio.gz -append "console=ttyS0" -nographic -no-reboot
```

Log : `/tmp/opencode/qemu_boot_libmount3.log`

```
[    2.70xxx] Run /init as init process
[    3.90xxx] systemd[1]: systemd 262.2 running in system mode (-PAM -AUDIT -SELINUX -APPARMOR +IMA +IPE +SMACK -SECCOMP -GNUTLS -OPENSSL -ACL -BLKID -CURL -ELFUTILS -FIDO2 -IDN2 -KMOD -LIBCRYPTSETUP -LIBCRYPTSETUP_PLUGINS -LIBFDISK -PCRE2 -PWQUALITY -P11KIT -QRENCODE -TPM2 -BZIP2 -LZ4 -XZ -ZLIB -ZSTD -BPF_FRAMEWORK -BTF -XKBCOMMON +UTMP -LIBARCHIVE)
[    3.90xxx] systemd[1]: Detected virtualization qemu.
[    3.90xxx] systemd[1]: Detected architecture x86-64.
[    3.92xxx] systemd[1]: Initializing machine ID from random generator.
[    3.92xxx] systemd[1]: Hostname set to <AOS>.
[    3.95xxx] systemd[1]: Failed to copy os-release for propagation, ignoring: No such file or directory
[    4.06xxx] systemd[1]: Queued start job for default target default.target.
[    4.07xxx] systemd[1]: Reached target default.target.
[  OK  ] Reached target default.target.
[    4.08xxx] systemd[1]: Startup finished in 2.778s (kernel) + 1.281s (userspace) = 4.059s.
[    4.08xxx] systemd[1]: System is tainted: unmerged-usr
```

**Verdict boot final** : ✅ **SUCCESS**.

- Aucun `Failed to mangle mount options ...: Operation not supported`.
- Aucun `Failed to mount API filesystems.` / `Freezing execution.`.
- Aucun `Kernel panic - not syncing`.
- systemd PID1 est monté, a atteint `default.target`, `Startup finished` (≈ 4 s userspace).
- Le gestionnaire n'a pas été tué (terminé par le `timeout` du test).

### 5.2 Boot intermédiaire (preuve du correctif)

Boot `/tmp/opencode/qemu_boot_libmount2.log` (même kernel/initramfs, juste après ajout du
`systemd-executor`) : même progression jusqu'à `Reached target default.target`.

### 5.3 Boot final de référence (avant correctif) — `/tmp/opencode/qemu_boot_systemd6.log`

```
[    3.16xxx] systemd[1]: Failed to mangle mount options mode=01777: Operation not supported
[    3.16xxx] systemd[1]: Failed to mangle mount options nsdelegate,memory_recursiveprot,memory_hugetlb_accounting: Operation not supported
[!!!!!] Failed to mount API filesystems.
[    3.16xxx] systemd[1]: Freezing execution.
```

---

## 6. Bilan

| Étape | Avant correctif | Après correctif |
|---|---|---|
| Shared libs systemd (PID1) | OK (boots 5/6) | OK |
| `mount_option_mangle` / libmount | `HAVE_LIBMOUNT 0` → `-EOPNOTSUPP` | `HAVE_LIBMOUNT 1` (libmount 2.41.3) |
| `Failed to mangle mount options ...` | ✅ présent | ✅ **absent** |
| `Failed to mount API filesystems.` | ✅ présent | ✅ **absent** |
| `Freezing execution.` | ✅ présent | ✅ **absent** |
| `default.target` reached | ❌ non | ✅ **oui** (`[ OK ] Reached target default.target`) |
| `Startup finished` | ❌ non | ✅ **oui** (~4.06 s userspace) |

**Correctif final** : rebuild systemd avec libmount (`-Dlibmount=enabled`) + ajout des
binaries/libs nécessaires dans l'initramfs (systemd + libsystemd + libmount + deps +
`systemd-executor`).

---

## 7. Remédiations / contremesures éventuelles (pour le rapport)

- ✅ Option retenue : corriger le **build systemd** (reconfigurer avec libmount détecté) —
  solution retenue car c'était un défaut de build cross (feature auto/désactivée faute de
  `libmount.pc` + headers).
- Options de montage via init avant exec systemd (`aos-init3.c` : proc/sys/devtmpfs/tmpfs) :
  déjà en place ; elles ne servent plus ici car systemd PID1 fait le montage via libmount
  (désormais fonctionnel).
- Vérification LD : `LD_LIBRARY_PATH=/lib/x86_64-linux-gnu` utilisé via `execve` depuis
  `/tmp/opencode/initstage2/init` (init statique) ; OK pour les libs systemd et pour le dlopen
  de `libmount.so.1` dans l'initramfs.
- Vérification options tmpfs (`mode=0755`, `size=4m`, `nsdelegate`, `memory_recursiveprot`,
  `memory_hugetlb_accounting`, `mode=01777`) : plus aucune mangle failure ; montages
  (proc/sys/devtmpfs/tmpfs) réussis via libmount.

---

## 8. État final / suivi

- **Boot systemd complet** : ✅ **VALIDÉ** (initramfs → systemd PID1 → early API mounts →
  `default.target` → `Startup finished`).
- Fait avéré : kernel AOS 6.18.66 boot QEMU OK, systemd 262.2 OK, initramfs OK.
- Prochaines étapes éventuelles (hors périmètre boot agent) :
  - Vérifier le ciblage du graphical session (KDE/Wayland) derrière `default.target` ;
  - nettoyer les éventuels résidus `/run`, journal, udev dans le boot final ;
  - intégrer le `systemd-executor` + libs libmount dans le pipeline d'build/initramfs
    définitif de l'AOS (et non plus seulement le test manuel).

---

## 9. Annexes (preuves)

- Build log / meson : `/tmp/opencode/systemd-build/meson-logs/meson-log.txt`
- Config build : `/tmp/opencode/systemd-build/config.h` (`HAVE_LIBMOUNT 1` après correctif)
- Source systemd : `/tmp/opencode/systemd-src/src/shared/mount-util.c`, `src/core/main.c`
- Logs QEMU avant correctif : `/tmp/opencode/qemu_boot_systemd6.log`, `/tmp/opencode/qemu_boot_libmount*.log`
- Initramfs : `/tmp/opencode/initramfs-systemd.cpio.gz` (== `/home/aos/AOSLinux/build/initramfs/initramfs-systemd.cpio.gz`)
- Stage initramfs : `/tmp/opencode/initstage2`
- Build systemd : `/tmp/opencode/systemd-build`, install : `/home/aos/AOSLinux/build/systemd/install`
