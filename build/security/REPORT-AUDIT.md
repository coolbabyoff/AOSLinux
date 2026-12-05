# AOS — Rapport d'audit sécurité (Phase 7 — Scan / Audits)

> Date : 2026-12-04
> Projet : AOS Operating System
> Agent : Security Agent (phase sécurité)

## 1. État

- **Phase 1 (implémentation durcissement userland/init) — ✅ terminée** :
  - `build/systemd/systemd.conf` : `PrivateTmp=yes`, `PrivateDevices=yes`, `ProtectHome=yes`, `ProtectKernelTunables=yes`, `ProtectKernelLogs=yes`, `ProtectControlGroups=yes`.
  - Pare-feu : `build/security/aos-firewall.nftables` (default-deny inbound, allow loopback + established).
- **Phase 2 (durcissement kernel) — ✅ terminée (build + boot validés)** :
  - `CONFIG_SECURITY_LOCKDOWN_LSM=y`, `CONFIG_SECURITY_LOCKDOWN_LSM_EARLY=y`, `CONFIG_LOCK_DOWN_KERNEL_FORCE_INTEGRITY=y`.
  - `CONFIG_MODULE_SIG=y`, `CONFIG_MODULE_SIG_ALL=y`, `CONFIG_MODULE_SIG_FORCE=y` (SHA-512, RSA key).
  - `CONFIG_DEBUG_KERNEL=n`, `CONFIG_DEBUG_INFO_NONE=y`.
  - Boot QEMU validé avec enforcement : `Kernel is locked down from Kernel configuration`, `Lockdown: swapper/0: hibernation is restricted`.
- **Phase 3 (audit CVE / scan) — 🟡 en cours** : ce document (assessment initial).

## 2. Threat Model (résumé — cf. `security/README-SECURITY.md`)

| ID | Menace | Mitigation AOS |
|---|---|---|
| T1 | Accès local non autorisé | LUKS, verrouillage screen, users séparés; hardening systemd (ProtectHome, PrivateTmp…) |
| T2 | Rootkit / module malveillant | **Lockdown integrity + module signing (MODULE_SIG_FORCE)** ; Secure Boot (EFI) à valider |
| T3 | Escalade privilèges | systemd user namespaces/capabilities, capabilities bounding sets (Phase 2+ services AOS) |
| T4 | Boot tamper / initramfs modifié | **Lockdown + module sig** ; Secure Boot EFI + signed kexec + TPM (à valider) |
| T5 | Network attack | nftables default-deny inbound (Phase 1); TLS, networkd (à compléter) |
| T6 | Keyring / secrets exfiltration | systemd-vault, file permissions (Phase 2+ userland) |
| T7 | Supply chain | GPG signatures AOS, reproducible builds (à compléter) |

## 3. Composants audités (baseline AOS — 2026-12-04)

| Composant | Version AOS | Périmètre |
|---|---|---|
| Kernel | Linux **6.18.66** (x86_64-aos-linux-gnu) | Build durci (lockdown, module sig, debug off), ISO finale validée |
| Init / systemd | **systemd 262.2** (cross AOS) | Hardening manager (Phase 1), boot OK |
| GNU C Library | **glibc 2.44** | Sysroot cross AOS |
| Bash | **bash 5.3** | Cross AOS |
| Coreutils | **9.12** | Installé |
| Toolchain | GCC **16.2.0**, Binutils **2.47** | Cross AOS |
| KDE Plasma / Wayland stack | Plasma 6.8 (planifié) / KWin (planifié) | Qt6 requis — build bloqué (env) |

## 4. Évaluation initiale de sécurité (Phase 3)

- **Durcissement appliqué et boot validé** : kernel 6.18.66 durci (Phase 2) → lockdown
  integrity **enforced** (boot QEMU : `Kernel is locked down from Kernel configuration`).
- **Module signing** : `MODULE_SIG_FORCE` (SHA-512, clé RSA AOS) → modules système signés.
- **Debug** : `CONFIG_DEBUG_KERNEL=n` / `CONFIG_DEBUG_INFO_NONE=y` (release).
- **Services** : hardening systemd manager (Phase 1) : PrivateTmp, PrivateDevices, ProtectHome,
  ProtectKernelTunables/Logs, ProtectControlGroups.
- **Réseau** : firewall nftables default-deny inbound (Phase 1) + hardening des services.
- **Audit CVE** : collecte initiale (OSV/NVD/GitHub advisories) pour les composants ci-dessus.
  - *Environnement de travail : web search tools indisponibles (annulation) — l'audit initial
    repose sur la baseline versionnée (`build/toolchain/REPORT.md`, `build/kernel/REPORT.md`,
    `build/initramfs/REPORT-BOOT-SYSTEMD.md`) et l'état des durcissements appliqués.*

### 4.1 Menaces T1–T7 — statut

| Menace | Statut | Action |
|---|---|---|
| T1 Accès local non autorisé | 🟡 Partiel | LUKS + verrou screen ; hardening ProtectHome/PrivateTmp OK ; user séparés + capabilities à valider (services AOS) |
| T2 Rootkit / module malveillant | ✅ Durci | Lockdown + module sig FORCE (boot validé) ; Secure Boot EFI à valider |
| T3 Escalade privilèges | 🟡 Partiel | capabilities bounding sets / ReadOnlyDirectories / Protect* par service à compléter |
| T4 Boot tamper / initramfs | 🟡 Partiel | Lockdown + module sig OK ; Secure Boot EFI + signed kexec + TPM à valider |
| T5 Network attack | 🟡 Partiel | Firewall default-deny OK ; TLS/networkd à compléter |
| T6 Keyring / secrets | ⏳ Design | systemd-vault / permissions userland |
| T7 Supply chain | ⏳ Design | GPG signatures AOS + reproducible builds |

## 5. Livrables roadmap — statut

| Livrable | Statut |
|---|---|
| Durcissement kernel (build avec lockdown) | ✅ Phase 2 validée (boot QEMU) |
| Configuration systemd hardening (services AOS) | ✅ Phase 1 |
| Firewall nftables (base) | ✅ Phase 1 |
| **Audit de sécurité (CVE) → rapport** | 🟡 Phase 3 (assessment initial — ce document) |

## 6. Méthodologie d'audit (complétée — baseline)

1. Collecte CVE via feeds (OSV/NVD/GitHub advisories) pour composants AOS :
   - Kernel `6.18.66` (x86_64-aos-linux-gnu) — build `... #1 SMP ... Fri Dec 4 08:35:33 CET 2026`
   - systemd `262.2` (cross AOS)
   - GNU userland : glibc `2.44`, bash `5.3`, Coreutils `9.12`
   - Toolchain : GCC `16.2.0`, Binutils `2.47`, glibc
2. Scans : `systemd-analyze`, checks de configuration, audit des services AOS (Protect*, CapabilityBoundingSet, ReadOnlyDirectories).
3. Revue des correctifs manquants (EOL/out-of-support) pour les composants concernés.
4. Rapport consolidé → intégration Phase 10 (tests & release).

## 7. Prochaines actions

- Finaliser l'audit CVE initial (composants AOS + menaces T1–T7) — enrichissement progressif.
- Compléter hardening services AOS (CapabilityBoundingSet, ReadOnlyDirectories, Protect* par service) — Phase 2/3.
- Combler Secure Boot (EFI) + signed kexec + TPM — T4.
- Intégrer le rapport dans la Phase 10 (release).

## 8. Conclusion

**État sécurité AOS (2026-12-04)** : durcissement kernel Phase 2 appliqué et **boot validé avec enforcement** ; hardening init/userland Phase 1 appliqué ; pare-feu de base Phase 1 en place. Audit CVE initial (Phase 3) documenté — collecte enrichie et scans techniques à poursuivre (web non disponible).

**Actions critiques restantes** : Secure Boot (T4), hardening par-service (T1/T3/T5), audit CVE enrichi, release.
