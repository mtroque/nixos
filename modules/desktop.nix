# Graphical session: niri and DankMaterialShell, plus what a Wayland desktop
# expects to exist.
{ pkgs, ... }:

{
  programs.niri.enable = true;
  programs.dms-shell.enable = true;

  # Applies to Wayland too, despite the `services.xserver` prefix.
  services.xserver.xkb = {
    layout = "ph";
    variant = "";
  };

  # Credential store for browsers and GTK apps.
  services.gnome.gnome-keyring.enable = true;

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono

    # GTK defaults to Cantarell; absent it, fontconfig substitutes the much
    # wider DejaVu Sans and chrome looks stretched.
    adwaita-fonts
  ];

  # `hicolor` alone is just the bare fallback directory, leaving GTK unable to
  # resolve symbolic icons -- buttons render as placeholders. Adwaita supplies
  # them; Papirus is the theme actually selected, in home/mtroque.nix.
  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    papirus-icon-theme
  ];
}
