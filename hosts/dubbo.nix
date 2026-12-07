{ pkgs, ... }:

{
  imports = [
    ../hardware/dubbo.nix
    ./common.nix
    ../modules/wireguard.nix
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
