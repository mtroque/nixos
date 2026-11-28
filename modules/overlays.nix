# Packages that aren't in nixpkgs, or need a tweak on top of it.
{ ... }:

{
  nixpkgs.overlays = [
    (final: prev: {
      orca-ide = final.callPackage ../pkgs/orca-ide.nix { };

      # Antigravity's product.json declares `agy` as its CLI alias (the
      # equivalent of VS Code's `code`), but the nixpkgs package only installs
      # `antigravity`. Anything expecting the documented name -- Orca lists it
      # as an agent -- fails with "command not found" without this.
      antigravity = prev.antigravity.overrideAttrs (old: {
        postFixup = (old.postFixup or "") + ''
          ln -s antigravity "$out/bin/agy"
        '';
      });
    })
  ];
}
