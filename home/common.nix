{
  config,
  lib,
  pkgs,
  fenix,
  ...
}:

{
  home.packages =
    with pkgs;
    let
      qgisExt = qgis.override {
        extraPythonPackages = ps: [
          ps.pillow
          ps.duckdb
        ];
      };
    in
    [
      # applications
      qgisExt
      libreoffice
      inkscape
      nextcloud-client
      kdePackages.filelight
      godot
      geogebra6
      pdfpc
      wl-mirror
      bruno
      thunderbird
      gimp
      anki
      tor-browser
      vlc

      # CLI tools
      openssl
      openssl.dev
      libtool
      tree
      gotop
      killall
      file
      vim
      python315
      pandoc
      wget
      unzip
      nix-search
      maxima
      souffle
      gnupg
      pinentry-curses
      poppler-utils
      wl-clipboard
      pciutils

      # rust
      (fenix.packages.x86_64-linux.latest.withComponents [
        "cargo"
        "clippy"
        "rust-src"
        "rustc"
        "rustfmt"
      ])
      fenix.packages.x86_64-linux.latest.rust-analyzer

      # latex
      (texliveSmall.withPackages (ps: [
        ps.latexindent
        ps.chktex
      ]))

      # remarkable file converter
      (pkgs.callPackage ../pkgs/rmc.nix { })
    ];

  home.sessionVariables = {
    # required for codium to work on wayland
    NIXOS_OZONE_WL = "1";
  };

  home.sessionPath = [ "$HOME/.cargo/bin" ];
}
