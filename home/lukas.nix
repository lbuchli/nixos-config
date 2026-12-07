{ pkgs, hostname, ... }:

{
  imports = [
    ./common.nix
    ./modules/shell.nix
    ./modules/git.nix
    ./modules/editors/emacs.nix
    ./modules/editors/vscode.nix
    ./modules/editors/zed.nix
    ./modules/niri.nix
    ./modules/goose.nix
    ./modules/opencode.nix
    ./modules/playwright-mcp.nix
  ];

  home.username = "lukas";
  home.homeDirectory = "/home/lukas";

  programs.zsh.shellAliases = {
    nixos-switch = "sudo nixos-rebuild --flake /home/lukas/nixos-config#${hostname} switch";
    nixos-gc = "nix-collect-garbage --delete-older-than 7d && nixos-switch";
  };

  programs.git.settings = {
    user.name = "Lukas Buchli";
    user.email = "lukas.buchli@ost.ch";
    core.editor = "vim";
  };

  programs.vscode.profiles.default.extensions = with pkgs.vscode-extensions; [
    dracula-theme.theme-dracula
    vscodevim.vim
    james-yu.latex-workshop
  ];

  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 1800;
    enableSshSupport = true;
  };

  xdg.autostart.enable = true;
  programs.keepassxc = {
    enable = true;
    autostart = true;
    settings.FdoSecrets.Enabled = true;
  };

  home.stateVersion = "25.05";
}
