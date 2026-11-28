# Jellyfin media server, running on this machine.
{ ... }:

{
  services.jellyfin = {
    enable = true;

    # Opens 8096/8920 to the LAN. false still leaves localhost:8096 working.
    openFirewall = true;
  };

  # Admin account and libraries are configured in the web UI and live in
  # /var/lib/jellyfin, not in this repo.
}
