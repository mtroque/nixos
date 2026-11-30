# User-facing programs. Things needed in a root or rescue shell belong in
# modules/core.nix instead.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Agents and dev tooling
    claude-code
    codex
    antigravity-cli # `agy`
    orca-ide
    gh
    jq
    rclone

    # wl-copy/wl-paste: the Wayland clipboard from a shell. Orca carries its
    # own copy in its wrapper; this is for everything else.
    wl-clipboard

    discord

    # Toolchains for the projects in ~. Node 24 because one package.json
    # pins "node": "24.x" and the rest want >=22.
    nodejs_24
    pnpm
    docker-compose

    # FastAPI backend is FastAPI, requires-python >=3.12. uv manages the
    # per-project virtualenv; the interpreter itself comes from here.
    python312
    uv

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
