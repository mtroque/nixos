# User-facing programs. Things needed in a root or rescue shell belong in
# modules/core.nix instead.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Agents and dev tooling
    claude-code
    codex
    antigravity
    orca-ide
    gh
    jq

    discord

    # Optional yazi helpers: without these it still runs, but loses previews
    # and the fuzzy jump/search integrations.
    fd
    ripgrep
    fzf
    zoxide
    file
    poppler-utils
    p7zip
    imagemagick
  ];
}
