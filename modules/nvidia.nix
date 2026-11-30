# NVIDIA driver for the RTX 5070 Ti (GB203, PCI 10de:2c05, compute 12.0).
#
# This box has no iGPU, so the dGPU drives the display -- no prime offload, and a
# bad driver here means no desktop. boot.loader.systemd-boot.configurationLimit
# is 2, so the previous generation is the way back.
{ config, ... }:

{
  # The switch that turns the whole nvidia module on, even with no X server:
  # nixpkgs keys it off this list, not off services.xserver.enable. It also
  # blacklists nouveau and installs the EGL/GBM ICDs Wayland needs.
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    # Mandatory on Blackwell: the closed kernel module has no GB20x support, so
    # `open = false` here would simply fail to bind the card. (The userspace
    # half is still unfree -- allowUnfree in core.nix covers it.)
    open = true;

    # Required for any Wayland compositor. Implies nvidia-drm.modeset=1 and,
    # since driver 545, nvidia-drm.fbdev=1 -- niri needs both.
    modesetting.enable = true;

    # Explicit so a nixpkgs bump can't move it silently. Note this is *newer*
    # than nvidiaPackages.beta (595.45.04) in 26.05; the beta branch has fallen
    # behind production, so pinning `beta` would be a downgrade.
    package = config.boot.kernelPackages.nvidiaPackages.production;
  };

  # nixpkgs only adds these when services.xserver.enable is true, which it isn't
  # on a Wayland-only session. udev would autoload them off the PCI modalias
  # anyway, but greetd starts early enough that it is worth not racing it.
  # nvidia_uvm, which CUDA needs, is already loaded eagerly for open modules.
  boot.kernelModules = [
    "nvidia"
    "nvidia_modeset"
    "nvidia_drm"
  ];
}
