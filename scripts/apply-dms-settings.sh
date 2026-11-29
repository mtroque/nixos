#!/usr/bin/env bash
#
# Apply this repo's deliberate DankMaterialShell settings.
#
# DMS rewrites settings.json as you use its GUI, so the file cannot live in
# git. dms/settings-overlay.json holds only the keys we chose, and this merges
# them in, leaving everything else DMS manages alone. Idempotent.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OVERLAY="$REPO_DIR/dms/settings-overlay.json"
SETTINGS="${XDG_CONFIG_HOME:-$HOME/.config}/DankMaterialShell/settings.json"
WALLPAPER_SRC="$REPO_DIR/wallpapers"
WALLPAPER_DIR="$HOME/Pictures/wallpapers"

die() { printf 'error: %s\n' "$1" >&2; exit 1; }

command -v jq  >/dev/null || die "jq is not installed"
command -v dms >/dev/null || die "dms is not installed -- is DankMaterialShell enabled?"
[ -f "$OVERLAY" ] || die "missing overlay: $OVERLAY"

# --- wallpapers ------------------------------------------------------------
# Copied, not symlinked, so the directory stays writable and you can add
# wallpapers without a rebuild. Existing files are never overwritten.
mkdir -p "$WALLPAPER_DIR"
for src in "$WALLPAPER_SRC"/*; do
  [ -e "$src" ] || continue
  dest="$WALLPAPER_DIR/$(basename "$src")"
  if [ ! -e "$dest" ]; then
    cp "$src" "$dest"
    echo "installed wallpaper: $(basename "$src")"
  fi
done

# --- stale keybind fragment -------------------------------------------------
# niri never includes dms/binds.kdl (binds live in config.kdl so git owns
# them), but DMS's keybind cheatsheet still reads it and its generated entry
# names whichever terminal DMS auto-detected. Emptying the file keeps the
# cheatsheet showing the real binds. DMS recreates it empty, which is inert.
NIRI_DMS_BINDS="${XDG_CONFIG_HOME:-$HOME/.config}/niri/dms/binds.kdl"
if [ -s "$NIRI_DMS_BINDS" ]; then
  : > "$NIRI_DMS_BINDS"
  echo "emptied stale $NIRI_DMS_BINDS"
fi

# --- settings --------------------------------------------------------------
[ -f "$SETTINGS" ] || die "no DMS settings at $SETTINGS -- launch DMS once first"

backup="$SETTINGS.bak.$(date +%s)"
cp "$SETTINGS" "$backup"

# Keep only the five most recent backups; this script is meant to be re-run.
ls -1t "$SETTINGS".bak.* 2>/dev/null | tail -n +6 | while read -r old; do rm -f "$old"; done

# Two merge strategies: top-level scalars merge recursively, but barConfigs is
# merged field-by-field into the existing bar object -- replacing the array
# wholesale would drop the ~40 other bar keys DMS stores alongside ours.
merged="$(jq \
  --slurpfile ov "$OVERLAY" \
  --arg wpdir "$WALLPAPER_DIR" \
  '
  ($ov[0] | del(._comment) | walk(if type == "string" then sub("WALLPAPER_DIR"; $wpdir) else . end)) as $o
  | . * ($o | del(.barConfigs))
  | if ($o.barConfigs? // null) != null
      and (.barConfigs | type) == "array"
      and (.barConfigs | length) > 0
    then .barConfigs[0] = (.barConfigs[0] * $o.barConfigs[0])
    else .
    end
  ' "$SETTINGS")"

# Never write a truncated or invalid file over working settings.
printf '%s' "$merged" | jq -e . > /dev/null || die "merge produced invalid JSON; left $SETTINGS untouched"
printf '%s\n' "$merged" > "$SETTINGS"
echo "merged overlay into $SETTINGS (backup: $backup)"

# --- apply -----------------------------------------------------------------
# DMS only re-reads settings.json at startup.
if pgrep -f 'quickshell.*dms|dms-shell' >/dev/null 2>&1; then
  dms restart >/dev/null 2>&1 || true
  echo "restarted DMS"
  sleep 3
fi

# Via IPC, not the settings file: this also triggers matugen to regenerate
# every app's palette.
wallpaper="$(jq -r --arg wpdir "$WALLPAPER_DIR" '.wallpaperPath // empty | sub("WALLPAPER_DIR"; $wpdir)' "$OVERLAY")"
if [ -n "$wallpaper" ] && [ -f "$wallpaper" ]; then
  dms ipc wallpaper set "$wallpaper" >/dev/null 2>&1 || true
  echo "wallpaper set: $wallpaper"
fi

echo "done."
