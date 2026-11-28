{
  description = "mtroque's NixOS configuration";

  inputs = {
    # Pinned to the 26.05 stable release. To track unstable instead, change to
    # "github:NixOS/nixpkgs/nixos-unstable".
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      # Make home-manager use the exact same nixpkgs as the system, so you
      # never end up with two different versions of a package.
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }@inputs:
    {
      # One entry per machine. Add a second host by creating hosts/<name>/ and
      # another attribute here; shared settings live in modules/.
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        # Passes `inputs` down to every module, so a module can reference
        # another flake input if it ever needs to.
        specialArgs = { inherit inputs; };

        modules = [
          ./hosts/nixos

          home-manager.nixosModules.home-manager
          {
            # Build home-manager as part of `nixos-rebuild switch`.
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.mtroque = import ./home/mtroque.nix;

            # If home-manager wants to write a dotfile that already exists on
            # disk, move the old one aside instead of failing the rebuild.
            home-manager.backupFileExtension = "hm-bak";
          }
        ];
      };
    };
}
