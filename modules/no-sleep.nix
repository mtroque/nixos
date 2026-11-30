# Never sleep on idle. This desktop also serves Jellyfin, so it has to stay
# reachable however long nobody touches the keyboard.
#
# Deliberately *not* here: masking sleep.target and friends. That would be the
# only absolute guarantee, but it also breaks a deliberate `systemctl suspend`,
# and nothing idle-driven needs it. The three things that could suspend on idle
# are logind, the TTY blanker, and DMS -- all three are pinned instead.
{ ... }:

{
  # systemd's own idle timer. "ignore" is already systemd's default, so this is
  # a no-op today; it is here so a future module that flips it has to collide
  # with this line rather than quietly winning.
  services.logind.settings.Login.IdleAction = "ignore";

  # The kernel blanks the text consoles after 10 minutes by default. Only
  # affects the TTYs, not the niri session, but inactive is inactive.
  boot.kernelParams = [ "consoleblank=0" ];
}
