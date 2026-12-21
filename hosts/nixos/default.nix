# Machine-specific configuration. Anything reusable belongs in ../../modules/.
{ ... }:

{
  imports = [
    ./hardware-configuration.nix

    ../../modules/core.nix
    ../../modules/desktop.nix
    ../../modules/apps.nix
    ../../modules/dev.nix
    ../../modules/ferry.nix
    ../../modules/gaming.nix
    ../../modules/login.nix
    ../../modules/no-sleep.nix
    ../../modules/nvidia.nix
    ../../modules/overlays.nix
    ../../modules/prowlarr.nix
    ../../modules/tailscale.nix
  ];

  networking.hostName = "nixos";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Current generation plus the previous, so a bad switch stays escapable.
  # Windows and firmware entries are auto-detected, not generations, so this
  # limit does not affect them.
  boot.loader.systemd-boot.configurationLimit = 2;

  # Password is set with `passwd`, not here.
  users.users.mtroque = {
    isNormalUser = true;
    description = "mtroque";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  # The release this machine was installed with: a compatibility marker for
  # on-disk state, NOT a version to bump when you upgrade NixOS.
  system.stateVersion = "26.05";
}
