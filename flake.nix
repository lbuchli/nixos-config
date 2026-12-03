{
  description = "System configuration flake";

  inputs = {
    self.submodules = true;
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    doom-emacs = {
      url = "github:doomemacs/core";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, home-manager, fenix, noctalia, ... }@inputs: {
    nixosConfigurations = let
      hosts = [ "dubbo" "ifs" ];
      config = hostname: {
        ${hostname} = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit hostname; inherit (inputs) fenix; };
          modules = [
            ./hardware/${hostname}.nix
            ./settings.nix
            ./system.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = { inherit hostname; inherit (inputs) noctalia doom-emacs; };
                users.lukas = import ./users/lukas.nix;
              };
            }
          ];
        };
      };
    in nixpkgs.lib.mergeAttrsList (map config hosts);
  };
}
