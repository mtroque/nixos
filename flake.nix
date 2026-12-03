{
  description = "mtroque's NixOS configuration";

  inputs = {
    # Swap to nixos-unstable here to track unstable instead.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      # Keep home-manager on the same nixpkgs as the system.
      inputs.nixpkgs.follows = "nixpkgs";
    };

    strata.url = "github:lgse/strata";

    dms-agent-pulse = {
      url = "path:/home/mtroque/dms-agent-pulse";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # git+file:, not path:, because the repo carries a ~200MB cargo target/
    # directory. A path: input copies the whole tree into the store on every
    # evaluation; git+file: takes only tracked files -- at the cost of needing
    # a commit in ~/baton before a change is visible here.
    baton = {
      url = "git+file:///home/mtroque/baton";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }@inputs:
    {
      # One attribute per machine; see README for adding a second.
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        # Makes flake inputs reachable from any module.
        specialArgs = { inherit inputs; };

        modules = [
          ./hosts/nixos

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.mtroque = import ./home;

            # Displace pre-existing dotfiles instead of failing the rebuild.
            home-manager.backupFileExtension = "hm-bak";
          }
        ];
      };
    };
}
