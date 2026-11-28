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
| `home/<user>.nix` | Home-manager config: user packages and dotfiles |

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

Jellyfin runs as a system service (`modules/jellyfin.nix`), reachable at
<http://localhost:8096> and on the LAN via `openFirewall = true`. Its libraries
and admin account are configured through the web UI and stored in
`/var/lib/jellyfin`, so that state is not in this repo.

## Out-of-tree packages

`pkgs/orca-ide.nix` repackages the official x86_64 `.rpm` for
[stablyai/orca](https://github.com/stablyai/orca), which isn't in nixpkgs and
ships no AppImage or `.deb`. To update it:

```sh
nix store prefetch-file --hash-type sha256 \
  https://github.com/stablyai/orca/releases/download/vX.Y.Z/orca-ide-X.Y.Z.x86_64.rpm
```

then bump `version` and `hash` in that file.

## Not tracked here (and why)

The DMS bar layout -- which widgets appear left/centre/right -- lives in
`~/.config/DankMaterialShell/settings.json`, which the DMS shell rewrites as
you use it. It's deliberately left out of git; changing it by hand needs a
`dms restart` afterwards, because DMS only re-reads that file on startup.

## Boot and login

`boot.loader.systemd-boot.configurationLimit = 1` keeps only the newest NixOS
generation in the boot menu. Windows and firmware entries are auto-detected by
systemd-boot rather than being NixOS generations, so they are unaffected.

The trade-off: picking an older generation at boot is no longer possible,
because those entries are gone. Older generations still exist on disk until
GC, so `sudo nixos-rebuild switch --rollback` from a running system still
works -- but the boot menu can no longer rescue a system that won't start.
Raise the limit if you want that safety net back.

`modules/login.nix` runs greetd on VT1 and logs straight into niri with no
password. If the session exits or fails to start, greetd falls back to tuigreet
rather than retrying the autologin, so a broken session can't lock you out;
Ctrl+Alt+F2 also still gives a plain getty.
