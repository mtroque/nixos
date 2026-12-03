# User-facing programs. Things needed in a root or rescue shell belong in
# modules/core.nix instead.
{
  pkgs,
  inputs,
  ...
}:

{
  home.packages = with pkgs; [
    # Agents and dev tooling
    claude-code
    codex
    antigravity-cli # `agy`

    # Hands working context between the three agents above. Run `baton
    # install` once after a rebuild to register its /baton skill and
    # PreCompact hooks in each harness -- those are dotfile edits that merge
    # into files other tools also write, so they are not declarative here.
    inputs.baton.packages.${pkgs.stdenv.hostPlatform.system}.default
    orca-ide
    gh
    jq
    rclone

    # wl-copy/wl-paste: the Wayland clipboard from a shell. Orca carries its
    # own copy in its wrapper; this is for everything else.
    wl-clipboard

    discord
    qbittorrent
    onlyoffice-desktopeditors

    # Toolchains for the projects in ~. Node 24 because one package.json
    # pins "node": "24.x" and the rest want >=22.
    nodejs_24
    pnpm
    docker-compose

    # FastAPI backend (requires-python >=3.12). uv manages the
    # per-project virtualenv; the interpreter itself comes from here.
    python312
    uv

    # CLI search, archive, and media inspection helpers.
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
