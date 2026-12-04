#!/bin/sh
# AOS — Lanceur de session KDE Plasma (AOS Shell / KDE Plasma Wayland)
# Phase KDE — AOS Operating System
#
# Lance la session KDE Plasma (compositor KWin en mode Wayland via plasma-workspace)
# en veillant à l'environnement de session requis.
#
# Usage (systemd system scope, via build/systemd/units/aos-desktop.service) :
#   ExecStart=/usr/bin/aos-kde-session
#
# L'environnement de session (XDG_RUNTIME_DIR, XDG_SESSION_TYPE, bus D-Bus user)
# est géré par systemd-logind ; ce lanceur se charge des valeurs par défaut.

export XDG_SESSION_TYPE="${XDG_SESSION_TYPE:-wayland}"
export XDG_SESSION_DESKTOP="${XDG_SESSION_DESKTOP:-AOS}"
export XDG_CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-AOS}"

exec /usr/bin/startplasma-wayland "$@"
