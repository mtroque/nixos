# Docker and nix-ld, for the projects in ~.
#
# Language toolchains are per-user and live in home/packages.nix; these two
# need system-level support, so they have to be here.
{ pkgs, ... }:

{
  # Python wheels from PyPI (torch, triton, pillow) are prebuilt manylinux
  # binaries that expect a /lib64 dynamic linker and dlopen their native deps
  # by bare soname. nix-ld answers both. Without it Python ML projects cannot even
  # `import torch`, and /lib64/ld-linux-x86-64.so.2 is just nixpkgs' stub-ld.
  programs.nix-ld = {
    enable = true;

    # Additive, not a replacement: the option's own config block appends a base
    # set (zlib, openssl, libxml2, xz, bzip2, stdenv.cc.cc, ...) and list-typed
    # options merge, so only what that set lacks is worth naming here.
    libraries = with pkgs; [
      glib
      libGL
    ];
  };

  virtualisation.docker = {
    enable = true;

    # Reclaim dangling images and stopped containers weekly.
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  # Lets `docker` run without sudo. Worth knowing: membership is equivalent
  # to root, since the daemon can bind-mount any path into a container.
  users.users.mtroque.extraGroups = [ "docker" ];
}
