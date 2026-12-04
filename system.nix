# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, fenix, emacs-overlay, hostname, settings, ... }:

{

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "lukas" ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  zramSwap = {
    enable = settings.usesZramSwap;
    priority = 100; # Higher than disk swap to prefer zram
    algorithm = "zstd";
    memoryPercent = 50;
  };
  systemd.oomd.enable = settings.usesZramSwap; # recommended when using zram swap

  networking.hostName = hostname; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true; # show battery status of connected devices
      };
    };
  };

  # Set your time zone.
  time.timeZone = "Europe/Zurich";

  # Select internationalisation properties.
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

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.displayManager.defaultSession = pkgs.lib.mkForce "niri";
  services.desktopManager.plasma6.enable = true;
  programs.kdeconnect.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "ch";
    variant = "de_nodeadkeys";
    options = "caps:swapescape";
  };

  # Configure console keymap
  console.keyMap = "sg";

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  virtualisation.docker = {
    enable = true;
    # storageDriver = "btrfs"; # if using btrfs
  };

  programs.niri.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  # TODO this should be in users/user.nix
  programs.zsh.enable = true;
  users.users = {
    lukas = {
        isNormalUser = true;
        shell = pkgs.zsh;
        description = "Lukas";
        extraGroups = [ "networkmanager" "wheel" "docker" ]
        ++ pkgs.lib.optional settings.hasVirtualization "libvirtd";
    };
  } // pkgs.lib.optionalAttrs settings.hasDemoUser {
    demo = {
        isNormalUser = true;
        shell = pkgs.zsh;
        description = "Demo Dominic";
        extraGroups = [ "networkmanager" "wheel" ];
    };
  };

  programs.firefox.enable = true;
  programs.vim.enable = true;

  nixpkgs.overlays = [ fenix.overlays.default ];

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (pkgs.lib.getName pkg) [
    "geogebra"
  ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; let
    qgisExt = qgis.override { extraPythonPackages = (ps: [ ps.pillow ps.duckdb ]); };
  in [
    # "Applications"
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
    # (import ./recipes/typos.nix { inherit pkgs; inherit lib; })
    thunderbird
    gimp
    anki
    tor-browser
    vlc

    openssl
    openssl.dev
    libtool
    docker-buildx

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
    rust-analyzer-nightly

    # niri
    kdePackages.yakuake
    kdePackages.kglobalaccel
    xwayland-satellite

    # latex
    (texliveSmall.withPackages (ps: [
      ps.latexindent
      ps.chktex
    ]))

    # remarkable file converter
    (import ./recipes/rmc.nix { inherit pkgs; })
  ]
    ++ pkgs.lib.optional settings.hasVirtualization swtpm;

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

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;
  services.locate.enable = true;

  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  services.llama-cpp = {
    enable = true;
    package = settings.llamaCppPackage;

    settings = {
      host = "localhost";
      port = 11434;
      models-preset = pkgs.writeText "llama-cpp-models-preset.ini" settings.llamaCppPreset;
     };
   };

  services.pcscd.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  programs.virt-manager.enable = settings.hasVirtualization;
  virtualisation.libvirtd = pkgs.lib.optionalAttrs settings.hasVirtualization {
      enable = true;
      qemu.swtpm.enable = true;
  };
  virtualisation.spiceUSBRedirection.enable = settings.hasVirtualization;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  services.printing = {
    enable = true;
    drivers = with pkgs; [
        cups-filters
        cups-browsed
    ];
  };

  programs.nix-ld.enable = true;

  # connect to wireguard vpn
  #
  services.resolved = {
    enable = true;
  };
  systemd.network = {
    networks."wg0" = {
      domains = [ "~." ];
      dns = [ "172.16.10.1" ];
      networkConfig = {
        DNSDefaultRoute = true;
      };
    };
  };
   networking.wg-quick.interfaces = {
    wg0 = {
      address = [
        "172.16.11.6/32"
        "2a02:168:5a10:2400::5/128"
      ];
      dns = [
        "172.16.10.66"
        "172.16.10.1"
        "2a02:168:5a10:1400:1:1:1:66"
        "2a02:168:5a10:1400:1:1:1:1"
      ];
      privateKeyFile = "/home/lukas/nixos-secrets/wireguard-private.key";
      peers = [
        {
          publicKey = "mHjwzsWXMmEogpc98n17//bkegfEpOOtUxMDnZC4xUQ=";
          allowedIPs = [
            "0.0.0.0/0"
            "::/0"
          ];
          endpoint = "loc.ludit.ch:51850";
          persistentKeepalive = 60;
        }
      ];
    };
  };
  #
  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?

}

