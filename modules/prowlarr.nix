# Prowlarr indexer proxy (+ FlareSolverr for Cloudflare-protected indexers),
# used by ferry-agent to search torrents over a single local JSON API on
# http://127.0.0.1:9696.
#
# Deliberately Prowlarr only -- no Radarr/Sonarr/Bazarr or hands-off library
# automation. Both services stay strictly loopback-only.
{ ... }:

{
  services.prowlarr = {
    enable = true;
    openFirewall = false;

    # Bind strictly to loopback in addition to keeping the firewall closed, so
    # Prowlarr is never reachable from LAN or Tailscale peers even if firewall
    # rules change. API keys and indexers live in /var/lib/prowlarr (owned by
    # the service's DynamicUser) and are never stored in this repo.
    settings.server = {
      bindaddress = "127.0.0.1";
      port = 9696;
    };
  };

  # Local proxy for Cloudflare-challenged public indexers (e.g. 1337x,
  # BitSearch). Wired into Prowlarr via Settings -> Indexers -> Add Indexer
  # Proxy -> FlareSolverr pointing at http://127.0.0.1:8191.
  services.flaresolverr = {
    enable = true;
    openFirewall = false;
    port = 8191;
  };

  # FlareSolverr defaults to HOST=0.0.0.0; pin it to loopback to match Prowlarr.
  systemd.services.flaresolverr.environment.HOST = "127.0.0.1";
}
