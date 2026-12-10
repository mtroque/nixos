# ferry's media agent, as a user service.
#
# A *user* service on purpose: the agent reads and writes the library as me, so
# running it as root would leave files this user cannot manage, and it is only
# useful while I am logged in anyway. The root-level piece -- publishing its
# port on the tailnet -- is in modules/ferry.nix.
#
# ferry's source stays out of this repo; only its CLI is referenced.
{ config, pkgs, ... }:

let
  # ferry's agent/package.json declares a `ferry-agent` bin, but nothing
  # installs it -- the name exists only in the CLI's own usage text. A wrapper
  # binary on PATH rather than a shell alias so it works everywhere: interactive
  # shells, scripts, subshells, and coding agents. Runs the checkout in ~/ferry
  # live so source edits take effect without a rebuild, while pinning bun to
  # this generation's immutable store path.
  ferryAgent = pkgs.writeShellScriptBin "ferry-agent" ''
    exec ${pkgs.bun}/bin/bun run "${config.home.homeDirectory}/ferry/agent/src/cli.ts" "$@"
  '';
in

{
  home.packages = [ ferryAgent ];

  systemd.user.services.ferry-agent-daemon = {
    Unit = {
      Description = "ferry media agent (file server + periodic library re-scan)";

      # Advisory only. A user manager cannot see system units, so an ordering
      # dependency on tailscaled is silently dropped rather than enforced --
      # what actually makes this converge is Restart below: if the agent starts
      # before the tailnet is up, it dies and is retried until it is.
      After = [
        "network-online.target"
        "tailscaled.service"
      ];
      Wants = [
        "network-online.target"
        "tailscaled.service"
      ];
    };

    Service = {
      # Uses the store-pinned wrapper above, not ~/.nix-profile/bin: a profile
      # path is a symlink home-manager regenerates on every switch, so a unit
      # pinned to it breaks when the profile is rebuilt out from under the
      # running service. A store path is immutable.
      ExecStart = "${ferryAgent}/bin/ferry-agent daemon";

      # The config holds a live server credential and is hand-managed at
      # chmod 600 -- see the note at the bottom of this file. %h so the unit
      # does not hardcode the home directory twice.
      Environment = [ "FERRY_AGENT_CONFIG=%h/.config/ferry/agent.json" ];

      # The daemon's whole reason to exist is that a library change noticed
      # late looks like a device bug ("the tablet cannot see season 5"), so a
      # dead agent must not stay dead. Short RestartSec because the common
      # failure is starting before the tailnet is ready, which resolves in
      # seconds.
      Restart = "always";
      RestartSec = 5;
    };

    # default.target, not multi-user.target: user units attach to the former,
    # and this should come up with the session.
    Install.WantedBy = [ "default.target" ];
  };

  # Deliberately absent:
  #
  # - `ferry-agent maintain`. It moves files and has a model in the loop, so it
  #   stays manually triggered.
  # - A home.file entry for ~/.config/ferry/agent.json. That file holds a live
  #   server token. home-manager would make it a symlink into /nix/store, which
  #   is world-readable, publishing the credential to every user and process on
  #   this box. There is no sops-nix/agenix here yet, so hand-managed at
  #   chmod 600 is the correct answer for now.
  # - A `cleanup` timer. See the summary -- cleanup is an unrecoverable delete.
}
