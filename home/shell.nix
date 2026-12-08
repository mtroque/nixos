# Bash plus a Starship prompt.
#
# The reference setup used Powerlevel10k, which is zsh-only. Starship gives
# the same segmented powerline look while staying on bash, so the login shell
# doesn't have to change.
{ ... }:

{
  programs.bash = {
    enable = true;
    historyControl = [
      "ignoredups"
      "ignorespace"
    ];
    historySize = 100000;
    shellAliases = {
      ".." = "cd ..";
      ll = "ls -lh";
      la = "ls -lah";
      # Rebuild from this repo without retyping the flake path.
      rebuild = "sudo nixos-rebuild switch --flake ~/nixos#nixos";

      # Vercel ships no nixpkgs package, so run it straight from npm. Always
      # current, but needs network on first use each time the npx cache is
      # garbage-collected.
      vercel = "npx --yes vercel@latest";

      # ferry's agent/package.json declares a `ferry-agent` bin, but nothing
      # installs it -- the name exists only in the CLI's own usage text, so
      # every manual command (enroll, maintain, cleanup, devices, runs) would
      # otherwise be typed as a full path to cli.ts.
      #
      # Plain `bun`, not a /nix/store path: unlike the daemon unit in
      # home/ferry.nix, an alias is only ever expanded in an interactive shell
      # that already has the profile's PATH, and a store path here would pin
      # the shell to a bun that rebuilds leave behind.
      ferry-agent = "bun run ~/ferry/agent/src/cli.ts";
    };
  };

  # Directory jumping for the shell.
  programs.zoxide = {
    enable = true;
    enableBashIntegration = true;
  };

  programs.starship = {
    enable = true;
    enableBashIntegration = true;

    settings = {
      add_newline = true;

      # Powerline segments: each block's background becomes the next one's
      # foreground, which is what produces the solid arrow joins.
      format = builtins.concatStringsSep "" [
        "[](surface0)"
        "$os$username"
        "[](bg:peach fg:surface0)"
        "$directory"
        "[](fg:peach bg:green)"
        "$git_branch$git_status"
        "[](fg:green bg:sapphire)"
        "$nodejs$rust$golang$python$nix_shell"
        "[](fg:sapphire bg:lavender)"
        "$time"
        "[ ](fg:lavender)"
        "$cmd_duration"
        "$line_break$character"
      ];

      palette = "catppuccin";
      palettes.catppuccin = {
        surface0 = "#313244";
        peach = "#fab387";
        green = "#a6e3a1";
        sapphire = "#74c7ec";
        lavender = "#b4befe";
        text = "#cdd6f4";
        base = "#1e1e2e";
      };

      username = {
        show_always = true;
        style_user = "bg:surface0 fg:text";
        style_root = "bg:surface0 fg:red";
        format = "[ $user ]($style)";
      };

      directory = {
        style = "fg:base bg:peach";
        format = "[ $path ]($style)";
        truncation_length = 3;
        truncation_symbol = "…/";
        substitutions = {
          "Documents" = "󰈙";
          "Downloads" = " ";
          "Pictures" = " ";
          "nixos" = "󱄅 ";
        };
      };

      git_branch = {
        symbol = "";
        style = "bg:green";
        format = "[[ $symbol $branch ](fg:base bg:green)]($style)";
      };
      git_status = {
        style = "bg:green";
        format = "[[($all_status$ahead_behind )](fg:base bg:green)]($style)";
      };

      nodejs = {
        symbol = "";
        style = "bg:sapphire";
        format = "[[ $symbol( $version) ](fg:base bg:sapphire)]($style)";
      };
      rust = {
        symbol = "";
        style = "bg:sapphire";
        format = "[[ $symbol( $version) ](fg:base bg:sapphire)]($style)";
      };
      golang = {
        symbol = "";
        style = "bg:sapphire";
        format = "[[ $symbol( $version) ](fg:base bg:sapphire)]($style)";
      };
      python = {
        symbol = "";
        style = "bg:sapphire";
        format = "[[ $symbol( $version) ](fg:base bg:sapphire)]($style)";
      };
      nix_shell = {
        symbol = "󱄅";
        style = "bg:sapphire";
        format = "[[ $symbol $name ](fg:base bg:sapphire)]($style)";
      };

      time = {
        disabled = false;
        time_format = "%R";
        style = "bg:lavender";
        format = "[[ 󰅐 $time ](fg:base bg:lavender)]($style)";
      };

      # Only shows up when something actually took a while.
      cmd_duration = {
        min_time = 2000;
        format = "[ took $duration]($style)";
        style = "fg:peach";
      };

      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
        vimcmd_symbol = "[❮](bold lavender)";
      };
    };
  };
}
