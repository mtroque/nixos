# Graphical session: niri and DankMaterialShell, plus what a Wayland desktop
# expects to exist.
{ inputs, lib, pkgs, ... }:

let
  strata = inputs.strata.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  programs.niri = {
    enable = true;
    # Disable the default nautilus D-Bus service so Strata owns FileManager1
    # and the file-chooser portal instead.
    useNautilus = false;
  };
  programs.dms-shell.enable = true;

  # Strata file manager and its Nix-managed desktop integrations (portal +
  # FileManager1 D-Bus service). Upstream's runtime installers refuse under
  # Nix because store paths go stale across updates.
  xdg.portal.extraPortals = [ strata.fileChooserPortal ];
  xdg.portal.config.niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce [
    "strata"
    "gtk"
  ];
  services.dbus.packages = [ strata.fileManagerService ];

  # Needed by Strata for network shares and disk management.
  services.gvfs.enable = true;
  services.udisks2.enable = true;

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

    # ImageMagick has no usable default font on NixOS and dies with "unable to
    # read font '(null)'", so ferry resolves one through `fc-match sans:bold`
    # at artwork-render time. That currently lands on a DejaVu TTF only because
    # dejavu-fonts arrives as a transitive dependency of something else -- name
    # it here so artwork rendering cannot silently degrade to a logged warning
    # if that dependency ever goes away.
    dejavu_fonts
  ];

  # `hicolor` alone is just the bare fallback directory, leaving GTK unable to
  # resolve symbolic icons -- buttons render as placeholders. Adwaita supplies
  # them; Papirus is the theme actually selected, in home/mtroque.nix.
  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    papirus-icon-theme
    strata
  ];
}
