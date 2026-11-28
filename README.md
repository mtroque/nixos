# nixos

NixOS configuration for my machines, as a flake.

## Layout

| Path | What lives there |
| --- | --- |
| `flake.nix` | Inputs (nixpkgs, home-manager) and one entry per machine |
| `flake.lock` | Exact pinned revisions of those inputs |
| `hosts/<name>/` | Per-machine config: bootloader, hostname, hardware scan |
| `modules/` | Reusable system config shared by every host |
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
