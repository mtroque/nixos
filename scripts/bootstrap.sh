#!/usr/bin/env bash
#
# Bring a freshly-switched machine up to the full setup.
#
# `nixos-rebuild switch` handles everything declarative. This script covers
# the leftovers: state owned by applications that rewrite their own config at
# runtime, which therefore cannot live in the Nix store.
#
# Run it after your first successful switch. Safe to re-run.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

step() { printf '\n==> %s\n' "$1"; }

step "DankMaterialShell settings (bar layout, wallpaper, theme templates)"
"$REPO_DIR/scripts/apply-dms-settings.sh"

step "Manual steps that cannot be scripted"
cat <<'MANUAL'
These need a human, and are deliberately not automated:

  1. User password        passwd
                          Not in the repo for obvious reasons.

  2. GitHub auth          gh auth login
                          Stores a token under ~/.config/gh. The credential
                          helper is already configured declaratively.

  3. Jellyfin setup       http://localhost:8096
                          Admin account and libraries live in
                          /var/lib/jellyfin, not here.

  4. Orca appearance      ./scripts/export-orca-theme.sh
                          Prints the palette to paste into Orca's settings.
                          Its config is a SQLite DB owned by a running
                          daemon, so it cannot be written from outside.
MANUAL

printf '\nBootstrap complete.\n'
