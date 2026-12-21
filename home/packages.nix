# User-facing programs. Things needed in a root or rescue shell belong in
# modules/core.nix instead.
{
  config,
  pkgs,
  inputs,
  ...
}:

let
  androidComposition = pkgs.androidenv.composeAndroidPackages {
    # bunny-budget-lite (Capacitor + AGP 8.13) and ferry's android/ both target
    # compileSdk/targetSdk 36. The Nix SDK directory is read-only, so Gradle
    # cannot auto-download missing components at build time; include both
    # 35.0.0 and 36.0.0 build-tools to cover AGP's default and compileSdk 36.
    platformVersions = [ "36" ];
    buildToolsVersions = [
      "35.0.0"
      "36.0.0"
    ];

    # `gomobile bind` for ferry's tsnet-android needs an NDK *inside* the SDK
    # directory. Composing it in is the only way to get one: `sdkmanager
    # --install ndk;...` cannot write into a /nix/store SDK, which is what
    # drove the ~/.cache/ferry-android-sdk symlink farm this replaces.
    # 29.0.14206865 is the sole NDK in nixpkgs 26.05 and the version
    # tsnet-android/Makefile's `doctor` target expects. ndkVersions alone is
    # inert -- compose-android-packages.nix only links the NDK when
    # includeNDK is set, so dropping it silently gives back an SDK with no
    # ndk/ directory at all.
    includeNDK = true;
    ndkVersions = [ "29.0.14206865" ];

    # Local APK testing via AVDs: the /nix/store SDK is read-only so
    # `sdkmanager` cannot fetch the emulator or system images on demand.
    # `includeEmulator` also exposes `emulator` in androidsdk's bin/;
    # `x86_64` matches KVM on this host and `google_apis` covers API 36.
    includeEmulator = true;
    includeSystemImages = true;
    systemImageTypes = [ "google_apis" ];
    abiVersions = [ "x86_64" ];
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
    onlyoffice-desktopeditors

    # Toolchains for the projects in ~. Node 24 because one package.json
    # pins "node": "24.x" and the rest want >=22.
    nodejs_24
    pnpm
    docker-compose

    # FastAPI backend (requires-python >=3.12; pkgs.python3 is 3.13) plus
    # common libraries for quick scripts and image inspection/generation
    # without spinning up a venv. Replaces bare python312 so `python3` does
    # not collide in the user profile; uv still manages per-project venvs.
    (python3.withPackages (
      ps: with ps; [
        pillow
        numpy
        requests
        pyyaml
      ]
    ))
    uv

    # Android APK builds (bunny-budget-lite `make apk` + Capacitor/Gradle,
    # ferry's android/ via its Gradle wrapper).
    jdk21
    androidComposition.androidsdk
    gnumake

    # ferry: bun runs the server and agent, ffmpeg/ffprobe drive the inventory
    # and artwork frames, imagemagick (below) composes the artwork, and rqbit
    # is auto-started on demand by ferry-agent on 127.0.0.1:3030 for torrent
    # downloads. gradle matches android/gradle/wrapper's 8.14.4 so the wrapper
    # has nothing to fetch; go + gomobile build tsnet-android's .aar.
    bun
    ffmpeg
    go
    gradle
    rqbit
    unzip

    # gomobile's wrapper only --set-default ANDROID_HOME, so the value above
    # wins at runtime; overriding androidPkgs makes its *fallback* the same
    # SDK and keeps its default composition (platform 37 + build-tools 37,
    # neither of which anything here uses) out of the closure.
    #
    # postPatch has to go. nixpkgs rewrites gomobile's work directory to
    # "$NIX_BUILD_TOP/gomobile-work" so that using gomobile *inside* a Nix
    # build does not embed a random temp path in the object files. Run from a
    # shell there is no NIX_BUILD_TOP, the path collapses to the relative
    # "gomobile-work", and gomobile puts it in GOPATH -- where Go refuses it:
    # "GOPATH entry is relative; must be absolute path". Clearing postPatch
    # restores upstream's mkdtemp. Nothing here builds with gomobile under
    # Nix, so the reproducibility that patch buys is not ours to lose.
    ((gomobile.override { androidPkgs = androidComposition; }).overrideAttrs { postPatch = ""; })

    # CLI search, archive, crypto, DB, and media inspection helpers.
    # librsvg puts `rsvg-convert` directly on PATH alongside imagemagick's
    # built-in RSVG delegate.
    fd
    ripgrep
    fzf
    zoxide
    file
    tree
    zip
    openssl
    sqlite
    poppler-utils
    p7zip
    imagemagick
    librsvg
  ];

  # Point Gradle and Android tooling at the Nix-managed JDK and SDK.
  home.sessionVariables = {
    JAVA_HOME = "${pkgs.jdk21.home}";

    # Go's own default, but it has to be said out loud: gomobile's wrapper
    # appends its own store path with `--suffix GOPATH`, and against an unset
    # GOPATH that *becomes* the only entry. Go then puts the module cache in
    # /nix/store and `gomobile bind` dies with "could not create module cache:
    # read-only file system". Naming it here keeps the writable path first.
    GOPATH = "${config.home.homeDirectory}/go";
    ANDROID_HOME = androidSdkRoot;
    ANDROID_SDK_ROOT = androidSdkRoot;
  };

  # Also expose the SDK at the default Linux path so tools and Makefiles that
  # fall back to ~/Android/Sdk work even before a fresh login picks up
  # home.sessionVariables.
  home.file."Android/Sdk".source = androidSdkRoot;
}
