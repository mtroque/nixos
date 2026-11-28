# Home-manager configuration: your user's packages and dotfiles.
#
# Anything here that writes a dotfile does so by symlinking a read-only file
# from /nix/store into your home directory. That means the file is no longer
# editable by hand -- you change it here and rebuild. That trade is the whole
# point: the config in git becomes the only source of truth.
{ pkgs, ... }:

{
  home.username = "mtroque";
  home.homeDirectory = "/home/mtroque";

  # Same meaning as system.stateVersion, but for home-manager's own state.
  # Set once, then leave it.
  home.stateVersion = "26.05";

  # Your user's packages. Prefer this over environment.systemPackages for
  # anything you interact with directly.
  home.packages = with pkgs; [
    claude-code
    codex
    antigravity
    orca-ide
    gh
    jq
  ];

  # --- Default terminal ------------------------------------------------------
  # Linux has no single switch for this, so set all three mechanisms.
  #
  # TERMINAL is the informal variable most scripts and launchers read.
  home.sessionVariables.TERMINAL = "ghostty";

  # xdg-terminals.list is the freedesktop spec, read by anything that shells
  # out to xdg-terminal-exec to open "a terminal".
  xdg.configFile."xdg-terminals.list".text = "com.mitchellh.ghostty.desktop\n";

  # --- Default applications --------------------------------------------------
  # Enabling this makes home-manager own ~/.config/mimeapps.list outright, so
  # every association has to be declared here -- anything set by hand or by an
  # installer is replaced on the next switch.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      # Firefox as the default browser. http/https cover links from other
      # apps; text/html covers opening a local .html file.
      "text/html" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/about" = "firefox.desktop";
      "x-scheme-handler/unknown" = "firefox.desktop";

      # For apps that ask the desktop portal to open a terminal.
      "x-scheme-handler/terminal" = "com.mitchellh.ghostty.desktop";

      # Claude Code installs this handler itself, into
      # ~/.local/share/applications. It has to be repeated here because this
      # module rewrites the whole file.
      "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
    };
  };

  # Read by CLI tools that want to open a page (git, gh, xdg-open fallbacks).
  home.sessionVariables.BROWSER = "firefox";

  # Installing an icon theme doesn't switch to it -- GTK still looks up
  # whatever `gtk-icon-theme-name` says. This module writes that into both
  # settings.ini and the dconf key, which is what GTK4/libadwaita actually
  # reads. DMS keeps owning colours via its own dank-colors.css in the same
  # directories; these are separate files, so they don't fight.
  gtk = {
    enable = true;

    # Installing a UI font isn't enough either: GTK keeps asking for its
    # built-in default (Cantarell) unless `gtk-font-name` names something
    # else. This is the font window titlebars and Firefox's tab strip use.
    font = {
      name = "Adwaita Sans";
      size = 11;
    };

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  programs.ghostty = {
    enable = true;
    enableBashIntegration = true;
    settings = {
      font-family = "JetBrainsMono Nerd Font";
      font-size = 11;

      # Colours come from ~/.config/ghostty/themes/dankcolors, which DMS
      # regenerates via matugen from the current wallpaper. That file is
      # therefore left mutable and untracked -- `dms matugen generate` rebuilds
      # it, and changing the wallpaper rewrites it on its own.
      theme = "dankcolors";

      # See through to the wallpaper. The theme's background colour still
      # applies, just with alpha, so DMS's generated palette keeps driving the
      # look.
      #
      # Deliberately no background-blur: Ghostty implements it with the KDE
      # blur protocol, which niri does not provide, so setting it would be a
      # silent no-op.
      background-opacity = 0.72;

      # Roomier than the 2px default. `balance` spreads the leftover pixels
      # from partial cells evenly instead of piling them on one edge.
      window-padding-x = 12;
      window-padding-y = 12;
      window-padding-balance = true;

      # Keep the GTK titlebar. Ghostty puts its tab bar and new-tab button
      # there, so turning decorations off takes those with it.
      window-decoration = "auto";

      cursor-style = "block";
      cursor-style-blink = true;
      mouse-hide-while-typing = true;

      copy-on-select = "clipboard";

      scrollback-limit = 10000000;
      confirm-close-surface = false;
    };
  };

  # --- niri ------------------------------------------------------------------
  # The main config is tracked in this repo; the dms/*.kdl fragments it
  # includes are generated by DankMaterialShell and stay mutable in
  # ~/.config/niri/dms/. niri resolves relative includes next to the symlink
  # rather than next to the store path, so this works.
  xdg.configFile."niri/config.kdl".source = ./niri/config.kdl;
  xdg.configFile."niri/local.kdl".source = ./niri/local.kdl;

  programs.git = {
    enable = true;
    settings = {
      user.name = "mtroque";
      user.email = "181335750+mtroque@users.noreply.github.com";
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;

      # Let gh supply GitHub credentials, so `git push` works without a
      # separate credential store or a PAT in a dotfile.
      credential."https://github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";
      credential."https://gist.github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";
    };
  };

  # Lets home-manager manage its own `home-manager` CLI and news.
  programs.home-manager.enable = true;
}
