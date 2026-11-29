# Steam needs system-level support rather than a plain package: an FHS
# sandbox for the runtime, udev rules for controllers, and its own firewall
# openings. Discord is just a package, so it lives in home/packages.nix.
{ ... }:

{
  programs.steam = {
    enable = true;

    # Only needed for Remote Play and Source dedicated servers; harmless
    # otherwise, but flip these off if you want the ports closed.
    remotePlay.openFirewall = false;
    dedicatedServer.openFirewall = false;

    # Proton-GE and friends, for titles without native Linux builds.
    extraCompatPackages = [ ];
  };

  # Steam is unfree, as is Discord; allowUnfree is set in core.nix.
  hardware.graphics.enable32Bit = true;
}
