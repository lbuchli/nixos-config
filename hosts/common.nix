{
  config,
  lib,
  pkgs,
  fenix,
  hostname,
  ...
}:

{
  imports = [
    ../modules/nix.nix
    ../modules/nixpkgs.nix
    ../modules/desktop.nix
    ../modules/docker.nix
  ];

  nixpkgs.extraOverlays = [ fenix.overlays.default ];
  nixpkgs.unfreePackages = [ "geogebra" ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  zramSwap = {
    enable = true;
    priority = 100;
    algorithm = "zstd";
    memoryPercent = 50;
  };
  systemd.oomd.enable = true;

  networking.hostName = hostname;
  networking.networkmanager.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General.Experimental = true;
  };

  time.timeZone = "Europe/Zurich";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_CH.UTF-8";
    LC_IDENTIFICATION = "de_CH.UTF-8";
    LC_MEASUREMENT = "de_CH.UTF-8";
    LC_MONETARY = "de_CH.UTF-8";
    LC_NAME = "de_CH.UTF-8";
    LC_NUMERIC = "de_CH.UTF-8";
    LC_PAPER = "de_CH.UTF-8";
    LC_TELEPHONE = "de_CH.UTF-8";
    LC_TIME = "de_CH.UTF-8";
  };

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.printing = {
    enable = true;
    drivers = with pkgs; [
      cups-filters
      cups-browsed
    ];
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  services.pcscd.enable = true;
  services.locate.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  programs.firefox.enable = true;
  programs.vim.enable = true;
  programs.zsh.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
  programs.nix-ld.enable = true;

  fonts = {
    fontDir.enable = true;
    fontconfig.enable = true;
    packages = with pkgs; [
      meslo-lgs-nf
      fira-code
      emacs-all-the-icons-fonts
      liberation_ttf
      liberation-sans-narrow
      nerd-fonts.symbols-only
    ];
  };

  system.stateVersion = "25.05";
}
