# Desktop-level user config: default applications, GTK appearance, and the
# niri config files.
{ pkgs, ... }:

{
  home.sessionVariables = {
    TERMINAL = "ghostty";
    BROWSER = "firefox";
  };

  # The freedesktop spec, read by anything calling xdg-terminal-exec.
  xdg.configFile."xdg-terminals.list".text = "com.mitchellh.ghostty.desktop\n";

  # Enabling this makes home-manager own ~/.config/mimeapps.list outright, so
  # every association must be declared here -- anything an installer writes to
  # that file is replaced on the next switch.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/about" = "firefox.desktop";
      "x-scheme-handler/unknown" = "firefox.desktop";

      # Firefox's built-in viewer; no separate PDF reader is installed.
      "application/pdf" = "firefox.desktop";

      "x-scheme-handler/terminal" = "com.mitchellh.ghostty.desktop";

      "inode/directory" = "io.github.lgse.Strata.desktop";

      # Claude Code registers this itself; repeated here because the file is
      # rewritten wholesale.
      "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
    };
  };

  # Installing a font, icon theme or cursor doesn't select it -- GTK keeps
  # asking for its built-in defaults until these names override them. Drives
  # window titlebars and Firefox's tab strip.
  gtk = {
    enable = true;
    font = {
      name = "Adwaita Sans";
      size = 11;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    cursorTheme = {
      name = "Bibata-Modern-Ice";
      package = pkgs.bibata-cursors;
      size = 24;
    };
  };

  # Also set it for Wayland-native apps, which read the XCURSOR_* env rather
  # than GTK settings. niri's own cursor is set in niri/local.kdl.
  home.pointerCursor = {
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursors;
    size = 24;
    gtk.enable = true;
  };

  # niri's environment block only covers processes niri itself spawns, so
  # anything launched from the DMS launcher still had no DISPLAY. Putting it
  # in environment.d gives it to the whole graphical session. Needs a
  # re-login, since the user manager reads this at startup.
  systemd.user.sessionVariables.DISPLAY = ":0";

  # niri is Wayland-only and ships no XWayland, so X11 apps -- Steam, most
  # games, older Electron builds -- cannot start at all. xwayland-satellite
  # provides an X server on demand; niri/local.kdl sets DISPLAY=:0 to match.
  systemd.user.services.xwayland-satellite = {
    Unit = {
      Description = "XWayland outside the compositor, for X11-only apps";
      BindsTo = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      Type = "notify";
      # The satellite signals readiness from a child process.
      NotifyAccess = "all";
      ExecStart = "${pkgs.xwayland-satellite}/bin/xwayland-satellite :0";
      StandardOutput = "journal";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # niri resolves relative includes next to the symlink rather than next to
  # the store path, which is what lets config.kdl pull in the mutable
  # DMS-generated fragments in ~/.config/niri/dms/.
  xdg.configFile."niri/config.kdl".source = ./niri/config.kdl;
  xdg.configFile."niri/local.kdl".source = ./niri/local.kdl;
}
