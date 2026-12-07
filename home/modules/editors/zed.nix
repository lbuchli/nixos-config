{ config, ... }:

{
  programs.zed-editor.enable = true;

  xdg.configFile."zed/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink ../../../configs/zed/settings.json;
}
