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
    gh
  ];

  programs.kitty = {
    enable = true;
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 11;
    };
    settings = {
      scrollback_lines = 10000;
      enable_audio_bell = false;
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user.name = "mtroque";
      user.email = "181335750+mtroque@users.noreply.github.com";
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
    };
  };

  # Lets home-manager manage its own `home-manager` CLI and news.
  programs.home-manager.enable = true;
}
