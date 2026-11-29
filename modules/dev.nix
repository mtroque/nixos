# Docker, for the projects in ~ that ship a docker-compose.yml.
#
# Language toolchains are per-user and live in home/packages.nix; Docker
# needs a system daemon and a group, so it has to be here.
{ ... }:

{
  virtualisation.docker = {
    enable = true;

    # Reclaim dangling images and stopped containers weekly.
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  # Lets `docker` run without sudo. Worth knowing: membership is equivalent
  # to root, since the daemon can bind-mount any path into a container.
  users.users.mtroque.extraGroups = [ "docker" ];
}
