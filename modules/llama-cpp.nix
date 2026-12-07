{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.llamaCpp;
in
{
  options.llamaCpp = {
    enable = lib.mkEnableOption "the llama.cpp OpenAI-compatible server";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.llama-cpp;
      description = "The llama.cpp package to run.";
    };

    preset = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Contents of the models-preset INI file.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.llama-cpp = {
      inherit (cfg) enable package;
      settings = {
        host = "localhost";
        port = 11434;
        models-preset = pkgs.writeText "llama-cpp-models-preset.ini" cfg.preset;
      };
    };
  };
}
