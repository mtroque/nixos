# How the machine gets from power-on to a desktop.
#
# greetd replaces the plain getty on tty1 and starts niri directly, so there's
# no TTY login and no running `niri-session` by hand.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  niri-session = "${config.programs.niri.package}/bin/niri-session";
in
{
  services.greetd = {
    enable = true;

    settings = {
      # Runs once, on boot: log straight in as mtroque with no prompt.
      initial_session = {
        command = niri-session;
        user = "mtroque";
      };

      # Used every time after that -- i.e. when the session exits, whether
      # because you logged out or because niri failed to start. Without a
      # separate entry here, greetd would re-run the passwordless autologin,
      # and a session that crashes on startup would loop forever with no way
      # to get a shell. This greeter is the escape hatch.
      default_session = {
        command = "${lib.getExe pkgs.tuigreet} --time --remember --cmd ${niri-session}";
        user = "greeter";
      };
    };
  };

  # Autologin means nothing ever types a password at login, so the
  # gnome-keyring login keyring cannot be unlocked by one. Keyring-backed
  # secrets will prompt on first use per boot instead. 1Password is unaffected
  # -- it has always asked for its own password.
}
