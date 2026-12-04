# AOS — Spécification de démarrage de session KDE Plasma « AOS » (Phase KDE fonctionnelle)

> Date : 2026-12-04
> Projet : AOS Operating System
> Agent : KDE Agent (phase interface graphique — reprise en autonomie)

## 1. Objectif

Fournir la spécification complète du point d'entrée de la session graphique AOS
(KDE Plasma sous Wayland) afin de brancher le compositor KWin / plasma-workspace
lors de la phase KDE fonctionnelle (build du compositor).

## 2. Session

| Élément | Valeur |
|---|---|
| Session | KDE Plasma, nommée **« AOS »** |
| Compositor | KWin en mode Wayland (fallback X11 documenté en cas de pilote sans Wayland) |
| Type | Wayland (`XDG_SESSION_TYPE=wayland`) |
| Desktop id | `AOS` |

## 3. Chaîne de démarrage (boot → session)

```
default.target
  → graphical.target
    → graphical-session.target
      → aos-desktop.service (ExecStart=/usr/bin/aos-kde-session)
        → /usr/bin/aos-kde-session (build/kde/aos-kde-session.sh)
          → /usr/bin/startplasma-wayland (plasma-workspace)
            → KWin (Wayland) + plasma-desktop (shell AOS)
```

## 4. Environnement de session

- `XDG_SESSION_TYPE=wayland`, `XDG_SESSION_DESKTOP=AOS`, `XDG_CURRENT_DESKTOP=AOS`.
- `XDG_RUNTIME_DIR` : géré par systemd-logind (user session).
- Bus D-Bus user : géré par systemd-logind user manager.

## 5. Autostart (phase KDE fonctionnelle)

| Application | Cible | Priorité |
|---|---|---|
| AOS Shell (déco Plasma) | applets/panel, menu, thème | haute |
| AOS Control Center | settings desktop | moyenne |
| AOS First Start (wizard) | onboarding au premier boot | une fois |
| AOS Update / APM | mises à jour | normale |
| Applications AOS de base | — | selon utilisateur |

## 6. Sécurité de la session

- Lockdown kernel (Phase 2) : `Kernel is locked down from Kernel configuration`.
- Module signing (Phase 2) : modules système signés (`MODULE_SIG_FORCE`).
- Sandbox des services session (Phase 2+ : `Protect*`, capabilities) via unités AOS.
- Session Wayland isolée (socket `wayland` propre par session).

## 7. Critères de validation fonctionnelle (phase KDE)

- [ ] Compositor KWin Wayland démarre depuis la session AOS.
- [ ] Session Plasma AOS (Wayland) aboutit à un bureau fonctionnel.
- [ ] AOS Shell / Control Center / First Start répondent.
- [ ] Retour utilisateur vers systemd graphical chain OK (pas de régression boot).

## 8. État

- [x] Spécification session + lanceur + unités (Phase KDE integration) ✅
- [ ] Session KDE Plasma fonctionnelle (Wayland) derrière le default.target — **phase KDE fonctionnelle** (build compositor).
