# The system-level half of ferry: publishing the agent's port on the tailnet.
#
# This is a system unit rather than a user one because `tailscale serve` writes
# into tailscaled's own state, which only root can do. The agent process itself
# is a user service -- see home/ferry.nix.
{ config, ... }:

{
  # Allow direct LAN access (e.g. phone on the same Wi-Fi) to the ferry media
  # agent without routing traffic through the tailnet.
  networking.firewall.allowedTCPPorts = [ 8788 ];

  # `tailscale serve` config persists in tailscaled's state, so this command is
  # idempotent and in principle a one-time manual step. It is a unit anyway so
  # that the mapping survives a tailscaled state reset (a logout, a wiped
  # /var/lib/tailscale, a new machine) instead of becoming an undocumented
  # thing that was typed once and forgotten.
  systemd.services.ferry-tailscale-serve = {
    description = "Publish the ferry agent on the tailnet";
    after = [ "tailscaled.service" ];
    wants = [ "tailscaled.service" ];
    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "oneshot";

      # Without this the unit shows as inactive/dead the moment it exits, which
      # is indistinguishable from never having run.
      RemainAfterExit = true;

      # --https terminates TLS using the node's tailnet cert and proxies to the
      # agent's loopback listener, so the video stream never leaves the tailnet.
      #
      # Deliberately NOT `tailscale funnel`: that would expose the library to
      # the public internet.
      ExecStart = "${config.services.tailscale.package}/bin/tailscale serve --bg --https 8443 http://127.0.0.1:8788";

      # On the first boot after a rebuild, tailscaled is running but the node is
      # not logged in yet (`tailscale up` is manual), and `serve` exits
      # non-zero. Retrying turns that from a permanently failed unit into one
      # that simply settles once the login happens. 30s keeps the retries well
      # under systemd's default start limit of 5 in 10s.
      Restart = "on-failure";
      RestartSec = 30;
    };
  };
}
