{ pkgs, ... }:

{
  imports = [
    ../hardware/dubbo.nix
    ./common.nix
    ../modules/wireguard.nix
    ../modules/llama-cpp.nix
  ];

  wireguard = {
    enable = true;
    addresses = [
      "172.16.11.6/32"
      "2a02:168:5a10:2400::5/128"
    ];
    dns = [
      "172.16.10.66"
      "172.16.10.1"
      "2a02:168:5a10:1400:1:1:1:66"
      "2a02:168:5a10:1400:1:1:1:1"
    ];
    privateKeyFile = "/home/lukas/nixos-secrets/wireguard-private.key";
    peer = {
      publicKey = "mHjwzsWXMmEogpc98n17//bkegfEpOOtUxMDnZC4xUQ=";
      allowedIPs = [
        "0.0.0.0/0"
        "::/0"
      ];
      endpoint = "loc.ludit.ch:51850";
      persistentKeepalive = 60;
    };
  };

  llamaCpp = {
    enable = true;
    package = pkgs.llama-cpp-vulkan;
    preset = ''
      [Gemma4:e2b]
      hf-repo = google/gemma-4-E2B-it-qat-q4_0-gguf
      hf-file = gemma-4-E2B_q4_0-it.gguf
      temp = 1.0
      repeat-penalty = 1.05
      top-p = 0.95
      top-k = 64
      ctx-size = 128000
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

  users.users.demo = {
    isNormalUser = true;
    shell = pkgs.zsh;
    description = "Demo Dominic";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  home-manager.users.lukas = import ../home/lukas.nix;
  home-manager.users.demo = import ../home/demo.nix;
}
