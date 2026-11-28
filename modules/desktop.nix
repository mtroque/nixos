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

    # GTK's built-in default UI font is Cantarell. With it absent, fontconfig
    # substituted DejaVu Sans -- a much wider face -- which is why window
    # titlebars and Firefox's tab strip looked stretched. Adwaita Sans is what
    # current GTK/libadwaita is actually designed around.
    adwaita-fonts
  ];

  # Without an icon theme the only one present is `hicolor`, which is just the
  # bare fallback directory. GTK then fails to resolve named symbolic icons
  # and draws placeholders instead -- that's why Ghostty's new-tab button had
  # no plus sign. Adwaita is GTK's own default theme and supplies them.
  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    papirus-icon-theme
  ];
}
