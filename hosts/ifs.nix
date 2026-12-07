{ pkgs, ... }:

{
  imports = [
    ../hardware/ifs.nix
    ./common.nix
    ../modules/nvidia.nix
    ../modules/virtualization.nix
    ../modules/llama-cpp.nix
  ];

  nvidia = {
    enable = true;
    prime = {
      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:1@0:0:0";
    };
  };

  virtualization.enable = true;

  llamaCpp = {
    enable = true;
    package = pkgs.llama-cpp-cuda;
    preset = ''
      [Flint-1.1]
      hf-repo = unsloth/flint-v1.1-GGUF
      hf-file = flint-v1.1-UD-Q2_K_XL.gguf
      alias = unsloth/flint-v1.1-GGUF
      temp = 1.0
      repeat-penalty = 1.05
      top-p = 0.95
      top-k = 20
      ctx-size = 256000
    '';
  };

  users.users.lukas = {
    isNormalUser = true;
    shell = pkgs.zsh;
    description = "Lukas";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
    ];
  };

  home-manager.users.lukas = import ../home/lukas.nix;
}
