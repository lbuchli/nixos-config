{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.virtualization;
in
{
  options.virtualization = {
    enable = lib.mkEnableOption "QEMU/KVM virtualization";
  };

  config = lib.mkIf cfg.enable {
    programs.virt-manager.enable = true;
    virtualisation.libvirtd.enable = true;
    virtualisation.libvirtd.qemu.swtpm.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;

    environment.systemPackages = [ pkgs.swtpm ];
    users.users.lukas.extraGroups = [ "libvirtd" ];

    home-manager.users.lukas.dconf.settings."org/virt-manager/virt-manager/connections" = {
      autoconnect = [ "qemu:///system" ];
      uris = [ "qemu:///system" ];
    };
  };
}
