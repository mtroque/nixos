# Graphical session: niri (scrollable-tiling Wayland compositor) and
# DankMaterialShell, plus the bits a Wayland desktop expects to exist.
{ pkgs, ... }:

{
  programs.niri.enable = true;
  programs.dms-shell.enable = true;

  # Keyboard layout. Applies to the Wayland session too, despite the
  # `services.xserver` prefix.
  services.xserver.xkb = {
    layout = "ph";
    variant = "";
  };

  # Secret store used by browsers and many GTK apps to save credentials.
  services.gnome.gnome-keyring.enable = true;

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
  ];
}
