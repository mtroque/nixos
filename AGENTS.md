# Working in this repo

NixOS flake for one machine (`nixosConfigurations.nixos`), with home-manager
pulled in as a NixOS module. `README.md` is the human-facing documentation and
is the better read for *what* lives where; this file is the short version plus
the conventions an agent is likely to get wrong.

## Where a change goes

| Change | File |
| --- | --- |
| A user-facing program | `home/packages.nix` |
| Something a root or rescue shell needs | `modules/core.nix` |
| System service, hardware, desktop stack | `modules/<area>.nix` |
| Dotfile or per-user setting | `home/<area>.nix` |
| A package not in nixpkgs, or a tweak to one | `pkgs/` + the overlay in `modules/overlays.nix` |
| Bootloader, hostname, disks | `hosts/nixos/` |

Prefer declarative config over a script. `scripts/` exists only for state that
an application rewrites at runtime and therefore cannot be a `/nix/store`
symlink -- see the README section on why.

## Rules

- **Never rebuild without being asked.** `nixos-rebuild switch` changes the
  running system; it is the user's call. Edit, verify, and tell the user to run
  `rebuild` (their shell alias in `home/shell.nix` for
  `sudo nixos-rebuild switch --flake ~/nixos#nixos`) unless extra steps are
  needed. (`git commit` and `git push`, by contrast, are expected -- see below.)
- **`git add` every new file.** A flake reads the repo through git, so an
  untracked `.nix` file is invisible to the build and produces a misleading
  "file not found" or missing-attribute error.
- **Do not hand-edit generated dotfiles.** Anything under `~/.config` that this
  repo owns is a read-only symlink into `/nix/store`; change the source here and
  rebuild. Files DMS owns (`~/.config/niri/dms/*.kdl`, DMS `settings.json`) are
  deliberately untracked -- do not import them into the repo.
- **`xdg.mimeApps` is all-or-nothing.** Enabling it makes home-manager own
  `~/.config/mimeapps.list` outright, so every association must be declared in
  `home/desktop.nix`. Adding one there is the only way it survives a switch.
- **Comment the *why*, not the *what*.** Every non-obvious line in this repo
  explains the failure it prevents. Match that -- a bare value with no reason
  is the thing most likely to be deleted later by someone who assumed it was
  cruft.

## Verifying without rebuilding

Evaluate what the config will produce:

```sh
nix eval --impure --json --expr \
  '(builtins.getFlake "/home/mtroque/nixos").nixosConfigurations.nixos.config.<attr>'
```

Build a single out-of-tree package after touching `pkgs/`:

```sh
nix build --no-link --print-out-paths --impure --expr \
  '(builtins.getFlake "/home/mtroque/nixos").nixosConfigurations.nixos.pkgs.orca-ide'
```

Check a niri config change (run from `~/.config/niri` so the relative `dms/`
includes resolve):

```sh
niri validate -c ~/nixos/home/niri/config.kdl
```

For an Electron app repackaged in `pkgs/`, remember it may shell out to real
binaries at runtime (`wl-copy`, `xclip`, ...). Those are not in a Nix build's
PATH and fail silently; grep the bundle's `app.asar` for the program name and
add it to the wrapper's `--prefix PATH`.

## Git

Work on `main` and commit directly; that is the whole history of this repo.

- One commit per logical change -- split the tree if a session produced two
  unrelated edits.
- Subject in the imperative, describing the effect ("Never sleep or blank on
  idle", not "edit no-sleep.nix"). Body explains the problem, when there is one
  worth explaining.
- Commit every change without being asked. Push on the user's next request;
  they treat a follow-up request as the signal that the previous change was
  fine in practice. This is a push policy, not evidence -- still verify by
  eval/build, and still report what was actually checked.
