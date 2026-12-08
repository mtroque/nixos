# nixos

NixOS configuration for my machines, as a flake.

## Layout

| Path | What lives there |
| --- | --- |
| `flake.nix` | Inputs (nixpkgs, home-manager) and one entry per machine |
| `flake.lock` | Exact pinned revisions of those inputs |
| `hosts/<name>/` | Per-machine config: bootloader, hostname, hardware scan |
| `modules/` | Reusable system config shared by every host |
| `pkgs/` | Packages not in nixpkgs, exposed via the overlay in `modules/overlays.nix` |
| `home/` | Home-manager config, split by area (packages, shell, terminal, desktop, git) |

## Rebuilding

```sh
sudo nixos-rebuild switch --flake ~/nixos#nixos
```

The `#nixos` suffix selects `nixosConfigurations.nixos` in `flake.nix`. It
matches the hostname by default, so plain `--flake ~/nixos` also works.

Try a change without making it the boot default:

```sh
sudo nixos-rebuild test --flake ~/nixos#nixos
```

Roll back a bad rebuild:

```sh
sudo nixos-rebuild switch --rollback
```

Old generations also appear in the systemd-boot menu, so a config that breaks
the graphical session is still recoverable by rebooting and picking the
previous entry.

## Updating packages

```sh
nix flake update                                    # bump every input
nix flake update nixpkgs                            # bump just one
sudo nixos-rebuild switch --flake ~/nixos#nixos
```

Commit the resulting `flake.lock` change -- that is the record of what version
of everything the system is actually running.

## Gotcha: flakes only see git-tracked files

A flake build reads the repo through git, so a new file that has never been
`git add`ed is **invisible** to the build and you get a confusing "file not
found" or "attribute missing" error. After creating any new `.nix` file:

```sh
git add .
```

## Adding a second machine

1. `mkdir -p hosts/laptop` and copy its `hardware-configuration.nix` in
   (generate with `nixos-generate-config --no-filesystems --root /`).
2. Write `hosts/laptop/default.nix`, importing whichever `modules/` apply.
3. Add a `nixosConfigurations.laptop` block to `flake.nix`.

## How this interacts with DankMaterialShell

DMS generates config for niri and for the terminal, and rewrites those files
whenever you change a theme, monitor layout, or keybind. So ownership is split:

| File | Owner | Tracked? |
| --- | --- | --- |
| `~/.config/niri/config.kdl` | this repo (`home/niri/config.kdl`) | yes |
| `~/.config/niri/dms/*.kdl` | DMS (`dms setup <name>`) | no |
| `~/.config/ghostty/config` | this repo (`home/mtroque.nix`) | yes |
| `~/.config/ghostty/themes/dankcolors` | DMS matugen | no |
| `~/.config/DankMaterialShell/settings.json` | the DMS GUI | no |

Two consequences worth remembering:

- **Keybinds live in `home/niri/config.kdl`**, not in `dms/binds.kdl`. That
  file is deliberately not `include`d, because DMS regenerates it and hardcodes
  whichever terminal it auto-detected. Defining binds in the tracked file keeps
  them in git and avoids two conflicting definitions of the same key.
- **`config.kdl` is a read-only symlink into `/nix/store`.** If DMS ever wants
  to add an `include` to it, that write will fail. The fix is to add the include
  to `home/niri/config.kdl` and rebuild -- the include list at the bottom of
  that file is kept deliberately complete to avoid this.

After changing theme, regenerate the terminal colours with:

```sh
dms matugen generate
```

Validate a niri config change before rebuilding (run it from
`~/.config/niri` so the relative `dms/` includes resolve):

```sh
niri validate -c ~/nixos/home/niri/config.kdl
```

## Services on this machine

The ferry media agent runs as a user service (`home/ferry.nix`), and
`modules/ferry.nix` publishes its loopback port over Tailscale (`tailscale
serve --https 8443`). Its agent config (`~/.config/ferry/agent.json`) holds a
live server credential, so it is hand-managed at `chmod 600` rather than stored
in this repo.

## Out-of-tree packages

`pkgs/orca-ide.nix` repackages the official x86_64 `.rpm` for
[stablyai/orca](https://github.com/stablyai/orca), which isn't in nixpkgs and
ships no AppImage or `.deb`. To update it:

```sh
nix store prefetch-file --hash-type sha256 \
  https://github.com/stablyai/orca/releases/download/vX.Y.Z/orca-ide-X.Y.Z.x86_64.rpm
```

then bump `version` and `hash` in that file.

## Boot and login

`boot.loader.systemd-boot.configurationLimit = 2` keeps the newest two NixOS
generations in the boot menu -- the current one plus the previous, so a switch
that breaks booting can be escaped from the menu itself. Windows and firmware
entries are auto-detected by systemd-boot rather than being NixOS generations,
so they are unaffected by the limit.

Older generations than those two still exist on disk until GC; they just are
not listed at boot. `sudo nixos-rebuild switch --rollback` from a running
system reaches them.

`modules/login.nix` runs greetd on VT1 and logs straight into niri with no
password. If the session exits or fails to start, greetd falls back to tuigreet
rather than retrying the autologin, so a broken session can't lock you out;
Ctrl+Alt+F2 also still gives a plain getty.

## Reproducing this setup on a new machine

```sh
git clone https://github.com/mtroque/nixos ~/nixos
sudo nixos-rebuild switch --flake ~/nixos#nixos
~/nixos/scripts/bootstrap.sh
```

The rebuild handles everything declarative. `bootstrap.sh` covers the rest and
tells you what still needs a human.

### Why scripts are needed at all

Some applications rewrite their own configuration at runtime, so their config
files cannot be read-only symlinks into `/nix/store`. For those, the repo
stores the settings we deliberately chose and a script merges them in:

| State | Owner | How it's reproduced |
| --- | --- | --- |
| DMS bar layout, wallpaper, matugen templates | DMS rewrites `settings.json` constantly | `dms/settings-overlay.json` + `scripts/apply-dms-settings.sh` |
| Wallpaper images | — | tracked in `wallpapers/`, copied out by the same script |
| `~/.config/niri/dms/*.kdl` | regenerated by DMS | not tracked; regenerate with `dms setup <name>` |
| Orca appearance | SQLite DB owned by a running daemon | `scripts/export-orca-theme.sh` prints values to paste |

### Scripts

| Script | What it does |
| --- | --- |
| `scripts/bootstrap.sh` | Runs the others, then lists the manual steps |
| `scripts/apply-dms-settings.sh` | Merges `dms/settings-overlay.json` into DMS's live settings, installs wallpapers, restarts DMS. Idempotent. |
| `scripts/export-orca-theme.sh` | Converts the current matugen palette into Orca's terminal colours. Re-run after changing wallpaper. |

`apply-dms-settings.sh` merges rather than overwrites: the overlay holds only
the keys we chose, so DMS keeps ownership of the ~40 other bar keys it stores,
and a DMS upgrade that adds new settings won't fight the repo. It backs up
`settings.json` before each run and keeps the five most recent.

### Deliberately not reproduced

These are secrets or machine state and should not be in a git repo:

- **User password** — set with `passwd`.
- **GitHub token** — `gh auth login`; the credential helper itself *is* declarative.
- **Ferry agent config** — `~/.config/ferry/agent.json` holds a live token and is hand-managed at `chmod 600`.
- **Disk UUIDs** — in `hosts/nixos/hardware-configuration.nix`, regenerate per machine.
