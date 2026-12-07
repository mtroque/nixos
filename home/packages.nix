# User-facing programs. Things needed in a root or rescue shell belong in
# modules/core.nix instead.
{
  pkgs,
  inputs,
  ...
}:

let
  androidComposition = pkgs.androidenv.composeAndroidPackages {
    # bunny-budget-lite (Capacitor + AGP 8.13) targets compileSdk/targetSdk 36.
    # The Nix SDK directory is read-only, so Gradle cannot auto-download missing
    # components at build time; include both 35.0.0 and 36.0.0 build-tools to
    # cover AGP's default and compileSdk 36.
    platformVersions = [ "36" ];
    buildToolsVersions = [
      "35.0.0"
      "36.0.0"
    ];
  };
  androidSdkRoot = "${androidComposition.androidsdk}/libexec/android-sdk";
in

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

    # Android APK builds (bunny-budget-lite `make apk` + Capacitor/Gradle).
    jdk21
    androidComposition.androidsdk
    gnumake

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

  # Point Gradle and Android tooling at the Nix-managed JDK and SDK.
  home.sessionVariables = {
    JAVA_HOME = "${pkgs.jdk21.home}";
    ANDROID_HOME = androidSdkRoot;
    ANDROID_SDK_ROOT = androidSdkRoot;
  };

  # Also expose the SDK at the default Linux path so tools and Makefiles that
  # fall back to ~/Android/Sdk work even before a fresh login picks up
  # home.sessionVariables.
  home.file."Android/Sdk".source = androidSdkRoot;
}
