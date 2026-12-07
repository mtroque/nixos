# Baseline: Nix daemon, networking, locale, time.
{ pkgs, ... }:

{
  nix.settings = {
    # Required by `nixos-rebuild --flake`.
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Lets this user add binary caches without sudo.
    trusted-users = [
      "root"
      "mtroque"
    ];

    # Hardlink identical store files.
    auto-optimise-store = true;
  };

  # Old generations are rollback targets, so keep two weeks of them.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nixpkgs.config.allowUnfree = true;

  # Required by androidenv.composeAndroidPackages in home/packages.nix.
  nixpkgs.config.android_sdk.accept_license = true;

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

  # Only what a root or rescue shell needs; user programs go in home/.
  environment.systemPackages = with pkgs; [
    git
    nano
  ];
}
