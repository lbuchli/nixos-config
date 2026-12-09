{ config, ... }:

{
  programs.zed-editor.enable = true;

  xdg.configFile."zed/settings.json".source =
    ../../../configs/zed/settings.json;
}
