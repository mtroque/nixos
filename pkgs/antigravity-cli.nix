# Antigravity CLI -- the terminal agent that replaced Gemini CLI, invoked as
# `agy`. Distinct from the `antigravity` editor in nixpkgs, which only happens
# to share the `agy` alias (product.json `aliasName`) and shadowed this.
#
# Google ships a prebuilt binary and no source, so this mirrors what
# https://antigravity.google/cli/install.sh downloads. To bump: read
# https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests/linux_amd64.json
# for the new version, build id and url, then `nix hash file` the tarball. The CLI's own
# background self-update can't work from the read-only store, so the wrapper
# below opts out of it with the binary's own AGY_CLI_DISABLE_AUTO_UPDATE.
# `agy update` run by hand ignores that flag and exits with "directory ... is
# not writable", which is the honest answer here: bump the version above.
{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "antigravity-cli";
  version = "1.5.20";

  # Google's download path carries an opaque per-release build id alongside the
  # version, so it changes on every bump too.
  buildId = "6722198040346624";

  src = fetchurl {
    url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${finalAttrs.version}-${finalAttrs.buildId}/linux-x64/cli_linux_x64.tar.gz";
    hash = "sha256-einVWf7YlkcahG4GcCPu6E5L7WBlTx3QyeAPcGcVZes=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 antigravity "$out/bin/agy"

    runHook postInstall
  '';

  # Installed as `agy` only: `antigravity` is the editor's name, and claiming it
  # here would make the two packages conflict in the same profile.
  #
  # The binary tries to replace itself on a timer, which can't work against the
  # store. --set-default so a shell can still re-enable it.
  postFixup = ''
    wrapProgram "$out/bin/agy" \
      --set-default AGY_CLI_DISABLE_AUTO_UPDATE 1
  '';

  meta = {
    description = "Antigravity CLI, Google's terminal coding agent";
    homepage = "https://antigravity.google/";
    license = lib.licenses.unfree;
    mainProgram = "agy";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
