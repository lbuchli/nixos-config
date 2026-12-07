{
  config,
  lib,
  noctalia,
  ...
}:

{
  imports = [ noctalia.homeModules.default ];

  programs.noctalia = lib.recursiveUpdate (import ../../configs/niri-noctalia.nix) {
    settings.wallpaper.default.path = "${config.home.homeDirectory}/wallpaper.jpg";
  };

  # wallpaper from https://unsplash.com/photos/aerial-view-of-pine-trees-in-mist-OYFHT4X5isg
  home.file."wallpaper.jpg".source = config.lib.file.mkOutOfStoreSymlink ../../images/wallpaper.jpg;

  xdg.configFile."niri" = {
    source = config.lib.file.mkOutOfStoreSymlink ../../configs/niri;
    recursive = true;
  };
}
