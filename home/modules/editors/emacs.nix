{
  config,
  lib,
  pkgs,
  doom-emacs,
  ...
}:

{
  home.packages = with pkgs; [
    ripgrep
    coreutils
    fd
    clang
    cmake
    gnumake
    pkg-config
    pandoc
    typst
    tinymist
  ];

  home.sessionVariables = {
    DOOMDIR = "${config.xdg.configHome}/doom";
    DOOMLOCALDIR = "${config.xdg.configHome}/doom-local";
  };

  home.sessionPath = [ "${config.xdg.configHome}/emacs/bin" ];

  programs.emacs = {
    enable = true;
    package = pkgs.emacs-pgtk;
  };

  services.emacs = {
    enable = true;
    defaultEditor = true;
    package = pkgs.emacs-pgtk;
  };

  xdg.configFile."doom" = {
    source = config.lib.file.mkOutOfStoreSymlink ../../../configs/doom;
    recursive = true;
  };

  # the doom config is an out-of-store symlink, so Nix can't detect changes to it;
  # a content manifest is the only way to know when a sync is actually needed
  home.activation.doom = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export PATH="${config.home.profileDirectory}/bin:$PATH"

    if [ ! -d "$HOME/.config/emacs" ]; then
      run cp -R --no-preserve=mode ${doom-emacs} "$HOME/.config/emacs"
    fi

    manifest="${config.xdg.cacheHome}/doom-config-manifest"
    current=$(find -L "$HOME/.config/doom" -type f -exec sha256sum {} + | sort)

    if [ ! -d "${config.xdg.configHome}/doom-local" ]; then
      run "$HOME/.config/emacs/bin/doom" install --force
      mkdir -p "${config.xdg.cacheHome}"
      printf '%s\n' "$current" > "$manifest"
    elif [ "$current" != "$(cat "$manifest" 2>/dev/null)" ]; then
      run "$HOME/.config/emacs/bin/doom" sync
      printf '%s\n' "$current" > "$manifest"
    fi
  '';
}
