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

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      fenix,
      noctalia,
      doom-emacs,
      ...
    }@inputs:
    {
      nixosConfigurations =
        let
          mkHost =
            hostname:
            nixpkgs.lib.nixosSystem {
              specialArgs = { inherit hostname fenix; };
              modules = [
                ./hosts/${hostname}.nix
                home-manager.nixosModules.home-manager
                {
                  home-manager = {
                    useUserPackages = true;
                    backupFileExtension = "backup";
                    extraSpecialArgs = {
                      inherit
                        hostname
                        fenix
                        noctalia
                        doom-emacs
                        ;
                    };
                  };
                }
              ];
            };
        in
        {
          dubbo = mkHost "dubbo";
          ifs = mkHost "ifs";
        };
    };
}
