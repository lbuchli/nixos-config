{ config, lib, ... }:

let
  allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) config.nixpkgs.unfreePackages;
in
{
  options.nixpkgs = {
    extraOverlays = lib.mkOption {
      type = lib.types.listOf lib.types.unspecified;
      default = [ ];
      description = "Overlays applied on top of nixpkgs.";
    };

    unfreePackages = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Names of packages allowed despite being unfree.";
    };
  };

  config = {
    nixpkgs.overlays = config.nixpkgs.extraOverlays;
    nixpkgs.config.allowUnfreePredicate = allowUnfreePredicate;

    # home-manager evaluates its own nixpkgs, so the predicate must be repeated there
    home-manager.sharedModules = [
      { nixpkgs.config.allowUnfreePredicate = allowUnfreePredicate; }
    ];
  };
}
