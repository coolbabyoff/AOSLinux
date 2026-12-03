# AOS - Sécurité (Spécification de durcissement)

> Document de sécurité — AOS Operating System
> Rôle : Security Agent (phase sécurité)

## État : ⏳ Phase 0 (spécification écrite — durcissements à implémenter)

## 1. Threat Model (cible)

| Identifier | Menace | Niveau | Mitigation cible |
|---|---|---|---|
| T1 | Accès local non autorisé | Élevé | LUKS, verrouillage screen, user séparés |
| T2 | Rootkit / kernel module malveillant | Élevé | Signed modules, lockdown, apparmor |
| T3 | Escalade privilèges (user → root) | Élevé | systemd user namespaces, capabilities |
| T4 | Boot tamper / initramfs modifié | Élevé | Secure Boot (EFI), signed kexec, TPM |
| T5 | Network attack (MITM, C2) | Moyen | TLS, firewall (nftables), networkd |
| T6 | Keyring / secrets exfiltration | Moyen | systemd-vault, file permissions |
| T7 | Supply chain (toolchain, paquets) | Élevé | GPG signatures AOS, reproducible builds |

## 2. Hardening kernel (checklist AOS)

- [ ] `CONFIG_SECURITY_LOCKDOWN_LSM=y` + `CONFIG_SECURITY_LOCKDOWN=y` (lockdown mode)
- [ ] `CONFIG_SECURITY_SELINUX=y` ou AppArmor (AOS vise un SELinux/AppArmor par défaut strict)
- [ ] Signed kernel modules (`CONFIG_MODULE_SIG`, `CONFIG_MODULE_SIG_ALL`)
- [ ] `CONFIG_DEBUG_KERNEL` / `CONFIG_DEBUG_INFO` à désactiver en release
- [ ] Kernel lockdown after early boot (EFI secure boot)
- [ ] `CONFIG_BINFMT` restrictif (pas de binfmt pour non-libre)

## 3. Hardening userland / systemd

- [ ] `systemd.conf` : `ProtectSystem=strict`, `PrivateTmp=yes`, `PrivateDevices=yes`, `ProtectHome=yes`
- [ ] services AOS : `CapabilityBoundingSet`, `ReadOnlyDirectories`, `ProtectKernelTunables`
- [ ] journald : local storage, no network forwarding by default

## 4. Pare-feu (nftables)

- [ ] Default deny inbound/outbound policies
- [ ] Allow loopback, established

## 5. Outils de vérification

- `systemd-analyze`, scans de vulnérabilités (CVE), `apm verify` (Phase APM)

## 6. Livrables roadmap
- [ ] Durcissement kernel (build avec lockdown)
- [ ] Configuration systemd hardening (services AOS)
- [ ] Firewall nftables (base)
- [ ] Audit de sécurité (CVE) → rapport
