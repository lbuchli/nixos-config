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
      config = hostname: let
        settings = import ./settings.nix { inherit hostname; };
      in {
        ${hostname} = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit hostname; inherit settings; inherit (inputs) fenix; };
          modules = [
            ./hardware/${hostname}.nix
            ./system.nix
            home-manager.nixosModules.home-manager {
              home-manager = {
                useUserPackages = true;
                backupFileExtension = "backup";
                users = {
                    lukas = import ./users/lukas.nix { inherit hostname; inherit settings; inherit (inputs) noctalia doom-emacs; };
                } // nixpkgs.lib.optionalAttrs settings.hasDemoUser {
                    demo = import ./users/demo.nix;
                };
              };
            }
          ] ++ nixpkgs.lib.optional settings.hasProprietaryNvidiaDrivers ./topics/proprietary-nvidia-driver.nix;
        };
      };
    in nixpkgs.lib.mergeAttrsList (map config hosts); 
  };
}
