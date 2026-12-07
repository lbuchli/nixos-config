{ config, lib, ... }:

let
  cfg = config.wireguard;
in
{
  options.wireguard = {
    enable = lib.mkEnableOption "the WireGuard VPN tunnel";

    addresses = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      description = "IP addresses assigned to the wg0 interface.";
    };

    dns = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      description = "DNS servers used over the VPN.";
    };

    privateKeyFile = lib.mkOption {
      type = lib.types.path;
      description = "File containing the WireGuard private key.";
    };

    peer = lib.mkOption {
      type = lib.types.submodule {
        options = {
          publicKey = lib.mkOption { type = lib.types.str; };
          allowedIPs = lib.mkOption { type = lib.types.listOf lib.types.str; };
          endpoint = lib.mkOption { type = lib.types.str; };
          persistentKeepalive = lib.mkOption {
            type = lib.types.int;
            default = 60;
          };
        };
      };
      description = "The VPN peer to connect to.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.resolved.enable = true;

    systemd.network.networks.wg0 = {
      domains = [ "~." ];
      dns = [ "172.16.10.1" ];
      networkConfig.DNSDefaultRoute = true;
    };

    networking.wg-quick.interfaces.wg0 = {
      address = cfg.addresses;
      dns = cfg.dns;
      privateKeyFile = cfg.privateKeyFile;
      peers = [ cfg.peer ];
    };
  };
}
