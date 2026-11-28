# Jellyfin media server, running on this machine.
{ ... }:

{
  services.jellyfin = {
    enable = true;

    # Opens TCP 8096/8920 and the UDP discovery ports so other devices on your
    # LAN can reach the server. Set to false if you only ever watch locally --
    # the web UI stays available at http://localhost:8096 either way.
    openFirewall = true;
  };

  # The service runs as its own `jellyfin` user, with state under
  # /var/lib/jellyfin. Finish setup (admin account, libraries) in the web UI at
  # http://localhost:8096 -- that configuration lives in the service's state
  # directory, not in this repo.
}
