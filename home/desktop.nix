# Desktop-level user config: default applications, GTK appearance, and the
# niri config files.
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    inputs.dms-agent-pulse.homeManagerModules.default
  ];

  services.dms-agent-pulse.enable = true;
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

      # Local video and audio files open in mpv (configured in home/media.nix).
      "video/mp4" = "mpv.desktop";
      "video/x-matroska" = "mpv.desktop";
      "video/webm" = "mpv.desktop";
      "video/quicktime" = "mpv.desktop";
      "video/x-msvideo" = "mpv.desktop";
      "video/mpeg" = "mpv.desktop";
      "video/ogg" = "mpv.desktop";
      "video/mp2t" = "mpv.desktop";
      "audio/mpeg" = "mpv.desktop";
      "audio/flac" = "mpv.desktop";
      "audio/ogg" = "mpv.desktop";
      "audio/mp4" = "mpv.desktop";
      "audio/opus" = "mpv.desktop";
      "audio/x-wav" = "mpv.desktop";
      "audio/wav" = "mpv.desktop";
      "audio/aac" = "mpv.desktop";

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

  # Keep Strata's palette in sync with DMS wallpaper changes via matugen's
  # user-template hook (`dms matugen generate` runs ~/.config/matugen/config.toml).
  xdg.configFile."matugen/templates/strata-theme.toml".text = ''
    name = "Matugen"
    background = "{{colors.surface.default.hex}}"
    surface = "{{colors.surface_container.default.hex}}"
    text = "{{colors.on_surface.default.hex}}"
    accent = "{{colors.primary.default.hex}}"
    danger = "{{colors.error.default.hex}}"
    muted = "{{colors.surface_container_high.default.hex}}"
    highlight = "{{colors.secondary_container.default.hex}}"
    border = "{{colors.outline_variant.default.hex}}"
    dim_text = "{{colors.on_surface_variant.default.hex}}"
    syntax_keyword = "{{colors.tertiary.default.hex}}"
    syntax_string = "{{colors.secondary.default.hex}}"
    syntax_constant = "{{colors.tertiary_fixed_dim.default.hex}}"
    syntax_type = "{{colors.primary.default.hex}}"
    syntax_preprocessor = "{{colors.on_surface_variant.default.hex}}"
  '';

  xdg.configFile."matugen/config.toml".text = ''
    [config]

    [templates.strata]
    input_path = "~/.config/matugen/templates/strata-theme.toml"
    output_path = "~/.config/strata/themes/matugen.toml"
  '';

  # Match the desktop's GTK UI font (Adwaita Sans) and Ghostty monospace font
  # (JetBrainsMono Nerd Font), since Strata isolates itself from gtk-4.0 CSS.
  xdg.configFile."strata/style.css".text = ''
    window,
    popover,
    tooltip {
      font-family: "Adwaita Sans", sans-serif;
    }

    .appearance-density-value,
    .icons-thumbnail-value,
    entry.preview-command-entry,
    .diagnostics-detail,
    .diagnostics-fix,
    .preview-text,
    .preview-text text,
    .preview-source-lines {
      font-family: "JetBrainsMono Nerd Font", monospace;
    }
  '';

  # qBittorrent rewrites qBittorrent.conf on exit with window geometry, column
  # widths, and history, so it cannot be a read-only /nix/store symlink. Patch
  # only our managed keys in place on activation so the rest of the Qt INI
  # (including @ByteArray values) stays intact.
  #
  # Web UI is bound to loopback only (127.0.0.1:8080) with LocalHostAuth=false
  # (qBittorrent's key for "Bypass authentication for clients on localhost") so
  # local tools like ferry-agent can talk to the API without credentials while
  # keeping it unreachable from the network.
  #
  # qBittorrent v5.x refuses to start the Web UI listener at all when no
  # credentials are configured ("WebUI: Credentials are not set"), even with
  # LocalHostAuth=false. The PBKDF2-HMAC-SHA512 (100,000 iterations) entry
  # below is hashed from a discarded random 256-bit password -- never used for
  # login since auth is bypassed on loopback and the listener is loopback-only,
  # so keeping it in git exposes no secret while satisfying v5.x's startup
  # check.
  home.activation.qbittorrentConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    conf_dir="${config.xdg.configHome}/qBittorrent"
    conf="$conf_dir/qBittorrent.conf"
    # Keep torrent payloads separate from browser downloads; pre-create the
    # directory so qBittorrent doesn't see a missing default save path on start.
    save_path="${config.home.homeDirectory}/Downloads/Torrents"
    webui_password_pbkdf2='"@ByteArray(z4HCQ/rGsgYXF+Xp6Qot2g==:fkTJhnEz0yNsj1MaGfuMZwD2Z/WznUqb8MDnG3d5+LO464fcyl+ki77gVCnnpK/XN+I/eifeOIW4RekfjCokHg==)"'
    run mkdir -p "$save_path"

    if [ -f "$conf" ]; then
      tmp="$(mktemp)"
      ${pkgs.gawk}/bin/awk -v save_path="$save_path" -v webui_password_pbkdf2="$webui_password_pbkdf2" '
        BEGIN {
          n_sec = 2
          sec[1] = "BitTorrent"
          sec[2] = "Preferences"

          n_keys["BitTorrent"] = 1
          keys["BitTorrent", 1] = "Session\\DefaultSavePath"
          vals["BitTorrent", "Session\\DefaultSavePath"] = save_path

          n_keys["Preferences"] = 6
          keys["Preferences", 1] = "WebUI\\Enabled"
          vals["Preferences", "WebUI\\Enabled"] = "true"
          keys["Preferences", 2] = "WebUI\\Address"
          vals["Preferences", "WebUI\\Address"] = "127.0.0.1"
          keys["Preferences", 3] = "WebUI\\Port"
          vals["Preferences", "WebUI\\Port"] = "8080"
          keys["Preferences", 4] = "WebUI\\LocalHostAuth"
          vals["Preferences", "WebUI\\LocalHostAuth"] = "false"
          keys["Preferences", 5] = "WebUI\\Username"
          vals["Preferences", "WebUI\\Username"] = "admin"
          keys["Preferences", 6] = "WebUI\\Password_PBKDF2"
          vals["Preferences", "WebUI\\Password_PBKDF2"] = webui_password_pbkdf2
        }
        function flush_section(s,    i, k) {
          if (!(s in n_keys)) return
          for (i = 1; i <= n_keys[s]; i++) {
            k = keys[s, i]
            if (!seen[s, k]) {
              print k "=" vals[s, k]
              seen[s, k] = 1
            }
          }
        }
        /^\[.*\]$/ {
          if (cur != "") flush_section(cur)
          cur = substr($0, 2, length($0) - 2)
          saw[cur] = 1
          print
          next
        }
        {
          if (cur in n_keys) {
            for (i = 1; i <= n_keys[cur]; i++) {
              k = keys[cur, i]
              if (index($0, k "=") == 1) {
                print k "=" vals[cur, k]
                seen[cur, k] = 1
                next
              }
            }
          }
          print
        }
        END {
          if (cur != "") flush_section(cur)
          for (s_i = 1; s_i <= n_sec; s_i++) {
            s = sec[s_i]
            if (!saw[s]) {
              print ""
              print "[" s "]"
              flush_section(s)
            }
          }
        }
      ' "$conf" > "$tmp"

      if ! cmp -s "$conf" "$tmp"; then
        run mv "$tmp" "$conf"
        rm -f "$tmp"
        # nixpkgs's Qt wrapper renames the binary to .qbittorrent-wrapped,
        # which Linux truncates to 15 chars (.qbittorrent-wr) in /proc/*/comm.
        if ${pkgs.procps}/bin/pgrep -x 'qbittorrent|\.qbittorrent-wr' >/dev/null 2>&1; then
          echo "warning: qbittorrent is running and will overwrite $conf on exit" >&2
        fi
      else
        rm -f "$tmp"
      fi
    else
      run mkdir -p "$conf_dir"
      if [ -z "''${DRY_RUN:-}" ]; then
        printf '[BitTorrent]\nSession\\DefaultSavePath=%s\n\n[Preferences]\nWebUI\\Enabled=true\nWebUI\\Address=127.0.0.1\nWebUI\\Port=8080\nWebUI\\LocalHostAuth=false\nWebUI\\Username=admin\nWebUI\\Password_PBKDF2=%s\n' "$save_path" "$webui_password_pbkdf2" > "$conf"
      fi
    fi
  '';
}
