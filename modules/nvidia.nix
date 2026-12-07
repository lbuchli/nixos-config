{ config, lib, ... }:

let
  cfg = config.nvidia;
in
{
  options.nvidia = {
    enable = lib.mkEnableOption "the proprietary NVIDIA driver";

    prime = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.submodule {
          options = {
            intelBusId = lib.mkOption { type = lib.types.str; };
            nvidiaBusId = lib.mkOption { type = lib.types.str; };
          };
        }
      );
      default = null;
      description = "PRIME settings for hybrid Intel/NVIDIA graphics.";
    };
  };

  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnfree = true;
    hardware.graphics.enable = true;
    services.xserver.videoDrivers = [ "nvidia" ];

    hardware.nvidia = {
      open = true;
      modesetting.enable = true;
      powerManagement.enable = true;
      prime = lib.mkIf (cfg.prime != null) {
        inherit (cfg.prime) intelBusId nvidiaBusId;
      };
    };

    boot.blacklistedKernelModules = [ "nouveau" ];
  };
}
