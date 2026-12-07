{ pkgs, ... }:

{
  programs.opencode = {
    enable = true;
    package = (pkgs.callPackage ../../pkgs/mk-nonos-wrapped.nix { }) {
      name = "opencode-nono";
      package = pkgs.opencode;
      binary = "opencode";
      profile = "nolabs-ai/opencode";
      allow = [
        "/nix"
        "/tmp"
        "/dev/shm"
        "~/.ghc-wasm/"
        "~/.cache"
      ];
      readFiles = [ "~/nixos-secrets/llmhub" ];
      extraArgs = [ "--standalone" ];
    };

    # schema: https://opencode.ai/docs/config/
    settings = {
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
          models = {
            best-code.name = "best-code";
          };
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
          enabled = false;
        };
      };
      autoupdate = false;
      permission = {
        edit = "ask";
        bash = "ask";
      };
    };
  };
}
