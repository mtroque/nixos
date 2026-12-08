# Tailscale client daemon. This is the transport ferry's agent depends on:
# video only ever moves over the tailnet, so without tailscaled the phone and
# tablet can reach the catalog (served from Vercel) but can download nothing.
{ ... }:

{
  services.tailscale = {
    enable = true;

    # Not the default -- the option defaults to false, which leaves UDP 41641
    # closed and forces every peer connection through a DERP relay. That still
    # *works*, so the symptom is not a failure but streaming that stalls and
    # rebuffers for no visible reason. Opening the port lets peers establish a
    # direct connection instead.
    openFirewall = true;
  };

  # useRoutingFeatures stays at "none": this host is neither an exit node nor a
  # subnet router, and the non-default values relax reverse-path filtering or
  # turn on IP forwarding -- neither of which should be on without a reason.

  # `sudo tailscale up` is still required once, by hand, after the rebuild. It
  # needs an interactive browser login, so it cannot be declared here. The
  # declarative alternative, services.tailscale.authKeyFile, would mean putting
  # an auth key on disk, and this repo has no secrets mechanism yet.
}
