{ config, lib, pkgs, hostname, settings, noctalia, doom-emacs, ... }:
let
  username = "lukas";
  goose-wrapped = import ../recipes/goose.nix { inherit pkgs; };
in {
  imports = [
    noctalia.homeModules.default
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.packages = with pkgs; [
    #emacs dependencies
    ripgrep
    coreutils
    fd
    clang
    cmake
    gnumake
    pkg-config
    pandoc
    typst
    tinymist # typst lsp

    # opencode dependencies
    nono
    playwright-mcp

    goose-wrapped
  ];

  xdg.desktopEntries.goose = {
    name = "Goose";
    genericName = "AI Agent Interface";
    comment = "Goose Desktop (sandboxed with nono)";
    exec = "${goose-wrapped}/bin/goose-desktop %U";
    icon = "${pkgs.goose-desktop}share/icons/hicolor/256x256/apps/goose-desktop.png";
    terminal = false;
    categories = [ "Development" "Utility" ];
    startupNotify = true;
  };

  home.activation.copyGooseConfig = let
    gooseCfg = (pkgs.formats.yaml { }).generate "goose-config.yaml" {
      GOOSE_MODE = "approve";
      GOOSE_PROVIDER = "custom_llmhub";
      GOOSE_MODEL = "best-code";
      GOOSE_TELEMETRY_OFF = true;
      extensions = {
        developer = {
          enabled = true;
          name = "developer";
          type = "builtin";
        };
        playwright = {
          enabled = false;
          name = "playwright";
          type = "streamable_http";
          uri = "http://localhost:8931/mcp";
        };
      };
    };
  in lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    install -Dm644 "${gooseCfg}" "$HOME/.config/goose/config.yaml"
  '';

  home = {
    sessionVariables = {
      DOOMDIR = "${config.xdg.configHome}/doom";
      DOOMLOCALDIR = "${config.xdg.configHome}/doom-local";
      NIXOS_OZONE_WL = "1"; # for codium to work on wayland
    };
    sessionPath = [
      "${config.xdg.configHome}/emacs/bin"
      "$HOME/.cargo/bin"
    ];
  };

  dconf.settings = {
  } // pkgs.lib.optionalAttrs settings.hasVirtualization {
    "org/virt-manager/virt-manager/connections" = {
      autoconnect = ["qemu:///system"];
      uris = ["qemu:///system"];
    };
  };

  # link files from this repo to ~/.config/
  xdg.configFile = let
    inherit (config.lib.file) mkOutOfStoreSymlink;
    inherit (lib) flatten flip pipe map mergeAttrsList;
    link = name: {
      ${name} = {
        source = config.lib.file.mkOutOfStoreSymlink "${../configs}/${name}";
        recursive = true;
      };
    };
  in mergeAttrsList (/* [{ # does not work anymore :( TODO find a solution. Right now: clone manually (git clone --depth 1 https://github.com/doomemacs/core ~/.config/emacs / ~/.config/emacs/bin/doom install)
    "emacs" = {
      source = doom-emacs;
      onChange = ''
        export PATH="/etc/profiles/per-user/lukas/bin":$PATH # emacs location
        export DOOMDIR="${config.home.sessionVariables.DOOMDIR}"
        export DOOMLOCALDIR="${config.home.sessionVariables.DOOMLOCALDIR}"
        if [ ! -d "$DOOMLOCALDIR" ]; then
          ${config.xdg.configHome}/emacs/bin/doom install --force
        else
          ${config.xdg.configHome}/emacs/bin/doom sync -u --force
        fi
      '';
    };
  }] ++ */ map link [ "doom" "goose" "niri" "zed" ]);

  programs.noctalia = import ../configs/niri-noctalia.nix { inherit username; };
  # wallpaper from https://unsplash.com/photos/aerial-view-of-pine-trees-in-mist-OYFHT4X5isg
  home.file."wallpaper.jpg".source = config.lib.file.mkOutOfStoreSymlink ../images/wallpaper.jpg;

  programs.bash.enable = false;
  programs.zsh = {
    enable = true;
    syntaxHighlighting.enable = true;
    history.size = 10000;

    zplug = {
      enable = true;
      plugins = [
        { name = "zsh-users/zsh-autosuggestions"; }
      ];
    };

    initContent = ''
    eval $(starship init zsh)
    '';

    shellAliases = {
      ll = "ls -alh";
      nixos-switch = "sudo nixos-rebuild --flake /home/lukas/nixos-config#${hostname} switch";
      nixos-gc = "nix-collect-garbage --delete-older-than 7d && nixos-switch";
    };

  };

  programs.nix-index.enable = true;

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = {
      add_newline = true;
      command_timeout = 1300;
      scan_timeout = 50;
      format = "$all$nix_shell$nodejs$lua$golang$rust$git_branch$git_commit$git_state$git_status\n$username$hostname$directory";
      character = {
        success_symbol = "[](bold green) ";
        error_symbol = "[✗](bold red) ";
      };
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.git = {
    enable = true;
    lfs.enable = true;

    settings = {
      user.name = "Lukas Buchli";
      user.email = "lukas.buchli@ost.ch";
      core.editor = "vim";
      init.defaultBranch = "main";
    };
  };

  programs.zed-editor = {
    enable = true;
  };

  programs.emacs = {
    enable = true;
    package = pkgs.emacs-pgtk;
  };

  services.emacs = {
    enable = true;
    defaultEditor = true;
    package = pkgs.emacs-pgtk;
  };

  programs.vscode = {
    enable = true;
    package = pkgs.vscodium;
    profiles.default.extensions = with pkgs.vscode-extensions; [
      dracula-theme.theme-dracula
      vscodevim.vim
      james-yu.latex-workshop
    ];
  };

  programs.opencode = {
    enable = true;
    package = pkgs.symlinkJoin {
      name = "opencode-nono";
      paths = with pkgs; [ nono opencode ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/opencode \
          --run 'exec ${pkgs.nono}/bin/nono run --allow /nix --allow /tmp --allow /dev/shm --allow ~/.ghc-wasm/ --allow ~/.cache --read-file ~/nixos-secrets/llmhub --profile nolabs-ai/opencode -- ${pkgs.opencode}/bin/opencode --standalone "$@"'
        '';
    };
    settings = { # schema: https://opencode.ai/docs/config/
      lsp = true;
      plugin = [ "opencode-models-discovery@2.3.1" ];
      provider = {
        llmhub = {
          npm = "@ai-sdk/openai-compatible";
          name = "IFS LLMHub";
          options = {
            baseURL = "https://api.llmhub.infs.ai/v1";
            apiKey = "{file:~/nixos-secrets/llmhub}";
          };
          models = builtins.listToAttrs (map (item: {
            name = item;
            value = { name = item; };
          }) settings.llmhubModels);
        };
        local-llama-cpp = {
          npm = "@ai-sdk/openai-compatible";
          name = "llama.cpp (local)";
          options = {
            baseURL = "http://localhost:11434/v1";
            modelsDiscovery = {
              enabled = true;
              smmartModelName = true;
            };
          };
        };
        llama-cpp-at-home = {
          npm = "@ai-sdk/openai-compatible";
          name = "llama.cpp (at home)";
          options = {
            baseURL = "http://172.16.10.166:8080/v1";
            modelsDiscovery = {
              enabled = true;
              smmartModelName = true;
            };
          };
        };
      };
      mcp = {
        playwright = {
          type = "remote";
          url = "http://localhost:8931/mcp";
          enabled = false; # can be enabled manually.
        };
      };
      autoupdate = false;
      permission = {
        edit = "ask";
        bash = "ask";
      };
    };
  };

  systemd.user.services.playwright-mcp = {
    Unit = {
      Description = "Playwright MCP Server (Firefox headless)";
      After = [ "network.target" ];
    };

    Service = {
      Type = "simple";
      ExecStart = ''
        ${pkgs.playwright-mcp}/bin/playwright-mcp \
          --browser=firefox \
          --isolated \
          --port=8931 \
          --headless \
          --viewport-size=1280x720
      '';
      Environment = [
        "PLAYWRIGHT_BROWSERS_PATH=${pkgs.playwright-driver.browsers}"
        "PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1"
      ];
      Restart = "on-failure";
      RestartSec = "3s";
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 1800;
    enableSshSupport = true;
  };

  programs.keepassxc = {
      autostart = true;
      enable = true;
      settings = {
          FdoSecrets.Enabled = true;
      };
  };
  xdg.autostart.enable = true;

  # The state version is required and should stay at the version you
  # originally installed.
  home.stateVersion = "25.05";
}
