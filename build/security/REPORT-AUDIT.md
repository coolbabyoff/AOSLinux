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
- **Phase 3 (audit CVE / scan) — 🟡 en cours**.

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

## 3. Livrables roadmap — statut

| Livrable | Statut |
|---|---|
| Durcissement kernel (build avec lockdown) | ✅ Phase 2 validée (boot QEMU) |
| Configuration systemd hardening (services AOS) | ✅ Phase 1 |
| Firewall nftables (base) | ✅ Phase 1 |
| **Audit de sécurité (CVE) → rapport** | 🟡 Phase 3 (ce document) |

## 4. Méthodologie d'audit (à formaliser)

1. Collecte CVE via feeds (OSV/NVD/GitHub advisories) pour composants AOS :
   - Kernel `6.18.66` (x86_64-aos-linux-gnu) — build `... #1 SMP ... Fri Dec 4 08:35:33 CET 2026`
   - systemd `262.2` (cross AOS)
   - GNU userland : glibc `2.44`, bash `5.3`, Coreutils `9.12`
   - Toolchain : GCC `16.2.0`, Binutils `2.47`, glibc
2. Scans : `systemd-analyze`, checks de configuration, audit des services AOS (Protect*, CapabilityBoundingSet, ReadOnlyDirectories).
3. Revue des correctifs manquants (EOL/out-of-support) pour les composants concernés.
4. Rapport consolidé → intégration Phase 10 (tests & release).

## 5. Prochaines actions

- Finaliser l'audit CVE initial (composants AOS + menaces T1–T7).
- Compléter hardening services AOS (CapabilityBoundingSet, ReadOnlyDirectories, Protect* par service) — Phase 2/3.
- Combler Secure Boot (EFI) + signed kexec + TPM — T4.
- Intégrer le rapport dans la Phase 10 (release).

## 6. Conclusion

**État sécurité AOS (2026-12-04)** : durcissement kernel Phase 2 appliqué et **boot validé avec enforcement** ; hardening init/userland Phase 1 appliqué ; pare-feu de base Phase 1 en place. Audit CVE en cours (Phase 3).
