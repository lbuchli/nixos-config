{ lib, pkgs, ... }:

{
  services.xserver.enable = true;
  services.displayManager.sddm.enable = true;
  services.displayManager.defaultSession = lib.mkForce "niri";
  services.desktopManager.plasma6.enable = true;
  programs.kdeconnect.enable = true;
  programs.niri.enable = true;

  services.xserver.xkb = {
    layout = "ch";
    variant = "de_nodeadkeys";
    options = "caps:swapescape";
  };
  console.keyMap = "sg";

  environment.systemPackages = with pkgs; [
    kdePackages.yakuake
    kdePackages.kglobalaccel
    xwayland-satellite
  ];
}
