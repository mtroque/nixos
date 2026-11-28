# Machine-specific configuration for this desktop.
# Anything that would differ on another machine belongs here; anything you'd
# want on every machine belongs in ../../modules/.
{ ... }:

{
  imports = [
    ./hardware-configuration.nix

    ../../modules/core.nix
    ../../modules/desktop.nix
    ../../modules/apps.nix
    ../../modules/jellyfin.nix
    ../../modules/login.nix
    ../../modules/overlays.nix
  ];

  networking.hostName = "nixos";

  # Bootloader. systemd-boot, EFI.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Keep the newest two NixOS generations in the boot menu: the current one
  # plus the previous, so a bad switch can still be escaped from the menu.
  # Auto-detected entries (Windows, firmware setup) are not generations and
  # are unaffected by this limit.
  boot.loader.systemd-boot.configurationLimit = 2;

  # Your user account. The password is set imperatively with `passwd`, not here.
  users.users.mtroque = {
    isNormalUser = true;
    description = "mtroque";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  # The NixOS release this machine was first installed with. This is a
  # compatibility marker for on-disk state (databases, etc.) and is NOT a
  # version to keep bumping -- leave it alone even after you upgrade NixOS.
  system.stateVersion = "26.05";
}
