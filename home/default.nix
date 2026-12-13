# Home-manager entry point. Each area lives in its own module; this file only
# carries identity and the import list.
#
# Dotfiles written by these modules become read-only symlinks into /nix/store,
# so they can't be edited by hand -- change them here and rebuild.
{ ... }:

{
  imports = [
    ./packages.nix
    ./shell.nix
    ./terminal.nix
    ./desktop.nix
    ./media.nix
    ./ferry.nix
    ./git.nix
  ];

  home.username = "mtroque";
  home.homeDirectory = "/home/mtroque";

  # Like system.stateVersion: a compatibility marker, not a version to bump.
  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
}
