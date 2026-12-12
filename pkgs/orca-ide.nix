# Orca, an agentic IDE. Not in nixpkgs and upstream ships only an .rpm for
# Linux, so this repackages the official x86_64 release.
#
# To update: bump `version`, then get the new hash with
#   nix store prefetch-file --hash-type sha256 <the url below>
{
  lib,
  stdenv,
  fetchurl,
  rpmextract,
  autoPatchelfHook,
  makeWrapper,
  wrapGAppsHook3,
  wl-clipboard,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libglvnd,
  libpulseaudio,
  libsecret,
  libxkbcommon,
  nspr,
  nss,
  pango,
  systemd,
  vulkan-loader,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "orca-ide";
  version = "1.4.304";

  src = fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${finalAttrs.version}/orca-ide-${finalAttrs.version}.x86_64.rpm";
    hash = "sha256-7fooqnryQCn2fZZ8JSJtmFdSX8I+4D24vBSghjoXiCg=";
  };

  nativeBuildInputs = [
    rpmextract
    autoPatchelfHook
    makeWrapper
    wrapGAppsHook3
  ];

  # The Chromium runtime set; autoPatchelfHook rewrites the prebuilt binary to
  # point at these.
  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libgbm
    libxkbcommon
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    systemd
    libx11
    libxscrnsaver
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxtst
    libxcb
    libxshmfence
  ];

  # dlopen()ed rather than linked, so autoPatchelf cannot find them in the ELF
  # headers. Chromium dlopen()s libsecret-1.so.0 for --password-store=gnome-libsecret;
  # without it in RUNPATH, os_crypt silently falls back to basic_text and Orca
  # refuses to persist its cloud login.
  runtimeDependencies = [
    libgbm
    libglvnd
    libpulseaudio
    libsecret
    vulkan-loader
  ];

  unpackPhase = ''
    runHook preUnpack
    rpmextract "$src"
    runHook postUnpack
  '';

  # The bundle ships musl-linked copies of some native modules beside the glibc
  # ones. Never loaded here, so leave them unpatched.
  autoPatchelfIgnoreMissingDeps = [ "libc.musl-x86_64.so.1" ];

  dontConfigure = true;
  dontBuild = true;

  # Wrap manually so GTK env and our flags land in one wrapper, not two.
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/libexec
    cp -r opt/Orca $out/libexec/orca

    # Present-but-not-setuid makes Electron refuse to start, and it cannot be
    # setuid root in the store. Removing it falls back to the unprivileged
    # user-namespace sandbox, which NixOS permits -- so this keeps the sandbox.
    rm -f $out/libexec/orca/chrome-sandbox

    install -Dm644 usr/share/applications/orca-ide.desktop \
      $out/share/applications/orca-ide.desktop
    substituteInPlace $out/share/applications/orca-ide.desktop \
      --replace-fail /opt/Orca/orca-ide $out/bin/orca-ide

    for icon in usr/share/icons/hicolor/*/apps/orca-ide.png; do
      dir=$(dirname "$(dirname "$icon")")
      install -Dm644 "$icon" "$out/share/icons/hicolor/$(basename "$dir")/apps/orca-ide.png"
    done

    # "Copy file/image to clipboard" shells out to wl-copy (keeping xclip off
    # PATH so terminal TUIs like agy use OSC 52 instead of writing to an
    # isolated X11 clipboard). Run under XWayland (--ozone-platform=x11) because
    # Electron 45's Wayland backend silently drops clipboard.writeText() calls
    # from async OSC 52 / terminal writes on niri; xwayland-satellite bridges
    # X11 clipboard writes to Wayland when Orca is focused.
    #
    # Name gnome-libsecret explicitly: Chromium's os_crypt backend detector does
    # not recognize XDG_CURRENT_DESKTOP=niri and falls back to basic_text even
    # when gnome-keyring-daemon is running, which makes Orca keep its cloud
    # login in memory only and drop it on every restart.
    makeWrapper $out/libexec/orca/orca-ide $out/bin/orca-ide \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : ${lib.makeBinPath [
        wl-clipboard
      ]} \
      --add-flags "--ozone-platform=x11" \
      --add-flags "--password-store=gnome-libsecret"

    runHook postInstall
  '';

  meta = {
    description = "Agentic IDE for running a fleet of parallel coding agents";
    homepage = "https://github.com/stablyai/orca";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "orca-ide";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
