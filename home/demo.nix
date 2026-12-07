{ pkgs, ... }:

{
  imports = [
    ./common.nix
    ./modules/shell.nix
    ./modules/git.nix
    ./modules/editors/vscode.nix
  ];

  home.username = "demo";
  home.homeDirectory = "/home/demo";

  home.packages = [ pkgs.nano ];

  programs.git.settings = {
    user.name = "Demo Dominic";
    user.email = "demodominic@gmail.com";
    core.editor = "nano";
  };

  programs.vscode.profiles.default = {
    extensions = with pkgs.vscode-extensions; [
      dracula-theme.theme-dracula
      mkhl.direnv
      haskell.haskell
    ];
    userSettings = {
      "editor.fontSize" = 15;
      "window.zoomLevel" = 2;
    };
  };

  home.stateVersion = "25.05";
}
