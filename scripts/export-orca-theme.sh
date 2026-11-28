#!/usr/bin/env bash
#
# Translate the current DMS/matugen palette into Orca's terminal theme colours.
#
# Why this is a script and not config: Orca keeps its settings in a SQLite
# database owned by a running daemon, and its themes are plugins verified by
# content hash. Neither can be written safely from outside the app. So this
# prints the values for you to paste into Orca's own settings UI instead.
#
# Orca's app chrome is set to `match-terminal`, so fixing the terminal colours
# retints the whole application.
#
# Re-run this after changing wallpaper -- DMS regenerates its palette, but
# Orca does not follow.
set -euo pipefail

SRC="${XDG_CONFIG_HOME:-$HOME/.config}/ghostty/themes/dankcolors"
OUT="${1:-}"

die() { printf 'error: %s\n' "$1" >&2; exit 1; }

[ -f "$SRC" ] || die "no generated palette at $SRC -- run 'dms matugen generate' first"

# dankcolors is Ghostty's format: named keys plus `palette = N=#rrggbb`.
# Orca wants the same 16 ANSI colours under libvte-style names.
read_palette() {
  awk '
    /^background /   { bg  = $3 }
    /^foreground /   { fg  = $3 }
    /^cursor-color / { cur = $3 }
    /^palette = /    { split($3, kv, "="); p[kv[1]] = kv[2] }
    END {
      n[0]="black";       n[1]="red";          n[2]="green";       n[3]="yellow"
      n[4]="blue";        n[5]="magenta";      n[6]="cyan";        n[7]="white"
      n[8]="brightBlack"; n[9]="brightRed";    n[10]="brightGreen";n[11]="brightYellow"
      n[12]="brightBlue"; n[13]="brightMagenta"; n[14]="brightCyan"; n[15]="brightWhite"

      printf "background\t%s\n", bg
      printf "foreground\t%s\n", fg
      printf "cursor\t%s\n",     cur
      for (i = 0; i < 16; i++) printf "%s\t%s\n", n[i], p[i]
    }
  ' "$SRC"
}

# Emit Orca's own theme JSON shape, matching the schema its bundled themes use.
to_json() {
  read_palette | awk '
    BEGIN { print "{"; print "  \"schemaVersion\": 1,"; print "  \"mode\": \"dark\","; print "  \"terminal\": {" }
    { rows[NR] = "    \"" $1 "\": \"" $2 "\"" }
    END {
      for (i = 1; i <= NR; i++) printf "%s%s\n", rows[i], (i < NR ? "," : "")
      print "  }"; print "}"
    }
  '
}

if [ -n "$OUT" ]; then
  to_json > "$OUT"
  echo "wrote $OUT"
else
  echo "Paste these into Orca -> Settings -> Terminal -> colour overrides."
  echo "Also set the terminal font to 'JetBrainsMono Nerd Font' to match Ghostty."
  echo
  read_palette | awk -F'\t' '{ printf "  %-14s %s\n", $1, $2 }'
  echo
  echo "JSON form (pass a path to write it to a file):"
  echo
  to_json | sed 's/^/  /'
fi
