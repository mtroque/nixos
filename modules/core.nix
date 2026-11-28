# Baseline system settings: the Nix daemon itself, networking, locale, time.
{ pkgs, ... }:

{
  nix.settings = {
    # Required for `nixos-rebuild --flake` and the modern `nix` CLI.
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Lets your user run builds that need elevated trust (e.g. using a
    # binary cache you add later) without sudo.
    trusted-users = [
      "root"
      "mtroque"
    ];

    # Hardlink identical files in the store. Saves a lot of disk over time.
    auto-optimise-store = true;
  };

  # Garbage-collect old generations weekly so /nix doesn't grow forever.
  # Old generations are your rollback targets, so keep two weeks of them.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nixpkgs.config.allowUnfree = true;

  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Manila";

  i18n.defaultLocale = "en_PH.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fil_PH";
    LC_IDENTIFICATION = "fil_PH";
    LC_MEASUREMENT = "fil_PH";
    LC_MONETARY = "fil_PH";
    LC_NAME = "fil_PH";
    LC_NUMERIC = "fil_PH";
    LC_PAPER = "fil_PH";
    LC_TELEPHONE = "fil_PH";
    LC_TIME = "en_PH.UTF-8";
  };

  # Tools you want available even when logged in as root or in a rescue shell.
  # User-facing programs belong in home/mtroque.nix instead.
  environment.systemPackages = with pkgs; [
    git
    nano
  ];
}
