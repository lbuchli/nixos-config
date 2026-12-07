{ pkgs, ... }:

{
  virtualisation.docker.enable = true;

  environment.systemPackages = [ pkgs.docker-buildx ];
  users.users.lukas.extraGroups = [ "docker" ];
}
