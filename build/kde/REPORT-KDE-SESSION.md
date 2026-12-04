# AOS — Rapport d'intégration session graphique KDE (Phase KDE)

> Date : 2026-12-04
> Projet : AOS Operating System
> Agent : KDE Agent (suite — reprise en autonomie après indisponibilité du sous-agent)

## 1. Contexte

- Boot validé de bout en bout (kernel AOS 6.18.66 → initramfs systemd 262.2 →
  systemd PID 1 → `default.target` OK — `Startup finished in 4.059s`).
- Objectif utilisateur : **réparer le boot → puis travailler en autonomie sur
  l'interface graphique KDE**.

## 2. Mission (KDE Agent)

Finaliser le wiring complet de la session graphique AOS derrière le
`default.target`, préparer les livrables d'intégration KDE.

## 3. Décisions de conception

| Aspect | Décision |
|---|---|
| Session | KDE Plasma sous Wayland, nommée **« AOS »** (déco KDE Plasma + AOS Shell) |
| Compositor | KWin en mode Wayland (fallback X11 documenté en cas de pilote) |
| Démarrage | Direct via systemd (pas de display manager intermédiaire) : `graphical-session.target` → `aos-desktop.service` → session Plasma AOS |
| Services | Ordres `systemd-logind` pour la gestion des sessions/seats |

## 4. Chaîne de boot graphique AOS (finalisée)

```
default.target
  → graphical.target            (via [Install] WantedBy=graphical.target sur aos.target)
    → graphical-session.target (nouveau : After=aos.target, Before=aos-desktop.service)
      → aos-desktop.service     (After=graphical-session.target, Requires=..., After/Wants logind)
        → session KDE Plasma (Wayland) — via plasma-workspace / startplasma-wayland
```

## 5. Livrables produits

- `build/systemd/units/graphical-session.target` — **créé** (maillon manquant).
- `build/systemd/units/aos-desktop.service` — **mis à jour** (`After/Wants systemd-logind.service`).
- `build/systemd/aos.target` — **mis à jour** (`WantedBy=graphical.target`, default final graphique).
- `build/kde/REPORT-KDE-SESSION.md` — ce rapport (intégration session graphique).

## 6. État

- [x] Wiring des unités systemd graphiques complet et cohérent :
      `default.target → graphical.target → graphical-session.target →
      aos-desktop.service`.
- [x] `aos-desktop.service` : syntaxe validée via `systemd-analyze verify`
      (seul avertissement attendu : `/usr/bin/aos-kde-session` absent du build host
      — présent sur le système AOS cible lors de la phase KDE fonctionnelle).
- [x] Chaîne boot → graphical session → desktop documentée.
- [x] **Phase KDE — livrable lanceur de session** : `build/kde/aos-kde-session.sh`
      (wrapper Wayland : XDG_SESSION_TYPE/DESKTOP, exec `startplasma-wayland`).
- [x] `aos-desktop.service` : `ExecStart=/usr/bin/aos-kde-session` (aligné).
- [x] Chaîne boot → graphical session → desktop documentée.
- [ ] Session KDE Plasma fonctionnelle (Wayland) derrière le default.target —
      phase ultérieure (build compositor + session réelle).
- [ ] Test boot complet avec la chaîne graphique (QEMU).

## 7. Prochaines étapes

1. Phase KDE fonctionnelle : compositor KWin Wayland + session Plasma AOS +
   AOS Shell + First Start / Control Center derrière le boot validé.
2. Phase sécurité (durcissement) → Phase installer → Release.

## 8. Invariants

- Pas de modification du `README.md` / `AOSLOGO.png` sans validation utilisateur.
- Aucune décision critique non validée.
- Périmètre KDE : `build/kde/`, `build/systemd/`, `desktop/` (intégration Plasma).
