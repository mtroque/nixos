# stablyai/orca -- "Orca", an agentic IDE. Not in nixpkgs, and upstream ships
# only an .rpm for Linux, so this repackages the official x86_64 release.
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
  version = "1.4.281";

  src = fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${finalAttrs.version}/orca-ide-${finalAttrs.version}.x86_64.rpm";
    hash = "sha256-aQcfLI7XTwcA/k53lYMhyEhdfLorHniJTC1qeVRfb40=";
  };

  nativeBuildInputs = [
    rpmextract
    autoPatchelfHook
    makeWrapper
    wrapGAppsHook3
  ];

  # The Chromium runtime set. autoPatchelfHook rewrites the prebuilt binary's
  # interpreter and RPATH to point at these.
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

  # dlopen()ed at runtime rather than linked, so autoPatchelf can't find them
  # by reading the ELF headers.
  runtimeDependencies = [
    libgbm
    libglvnd
    libpulseaudio
    vulkan-loader
  ];

  unpackPhase = ''
    runHook preUnpack
    rpmextract "$src"
    runHook postUnpack
  '';

  # The bundle ships musl-linked copies of some native modules alongside the
  # glibc ones. They are never loaded on a glibc system, so leave them
  # unpatched rather than dragging in a musl libc to satisfy them.
  autoPatchelfIgnoreMissingDeps = [ "libc.musl-x86_64.so.1" ];

  dontConfigure = true;
  dontBuild = true;

  # Wrap manually so the GTK/GSettings environment and our own flags end up in
  # one wrapper instead of two nested ones.
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/libexec
    cp -r opt/Orca $out/libexec/orca

    # Chromium's setuid sandbox helper can't be setuid root inside the nix
    # store. If it's present but not setuid, Electron refuses to start; with it
    # gone, Chromium falls back to the unprivileged user-namespace sandbox,
    # which NixOS permits. So removing it is what keeps the sandbox on.
    rm -f $out/libexec/orca/chrome-sandbox

    install -Dm644 usr/share/applications/orca-ide.desktop \
      $out/share/applications/orca-ide.desktop
    substituteInPlace $out/share/applications/orca-ide.desktop \
      --replace-fail /opt/Orca/orca-ide $out/bin/orca-ide

    for icon in usr/share/icons/hicolor/*/apps/orca-ide.png; do
      dir=$(dirname "$(dirname "$icon")")
      install -Dm644 "$icon" "$out/share/icons/hicolor/$(basename "$dir")/apps/orca-ide.png"
    done

    makeWrapper $out/libexec/orca/orca-ide $out/bin/orca-ide \
      "''${gappsWrapperArgs[@]}" \
      --add-flags "--ozone-platform-hint=auto" \
      --add-flags "--enable-features=WaylandWindowDecorations"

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
