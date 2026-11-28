# Packages that aren't in nixpkgs, exposed as if they were -- so the rest of
# the config can just say `pkgs.orca-ide`.
{ ... }:

{
  nixpkgs.overlays = [
    (final: _prev: {
      orca-ide = final.callPackage ../pkgs/orca-ide.nix { };
    })
  ];
}
