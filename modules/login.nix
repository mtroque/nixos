# Power-on to desktop: greetd replaces the getty on VT1 and starts niri
# directly, so there is no TTY login and no manual `niri-session`.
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
      # On boot: straight in, no prompt.
      initial_session = {
        command = niri-session;
        user = "mtroque";
      };

      # Used whenever the session exits. A greeter rather than a repeat of the
      # autologin, so a session that crashes on startup cannot loop forever
      # and lock you out.
      default_session = {
        command = "${lib.getExe pkgs.tuigreet} --time --remember --cmd ${niri-session}";
        user = "greeter";
      };
    };
  };

  # No password is typed at login, so the gnome-keyring login keyring cannot
  # be unlocked by one: keyring-backed secrets prompt once per boot instead.
}
