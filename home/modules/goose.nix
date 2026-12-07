{
  config,
  lib,
  pkgs,
  ...
}:

let
  goose = (pkgs.callPackage ../../pkgs/mk-nonos-wrapped.nix { }) {
    name = "goose-nono";
    package = pkgs.goose-cli;
    binary = "goose";
    profile = "nolabs-ai/goose";
    allow = [
      "/nix"
      "/tmp"
      "/dev/shm"
      "~/.ghc-wasm/"
      "~/.cache"
      "~/.config/goose"
      "~/.local/share/goose"
      "~/.local/state/goose"
    ];
    env.LLMHUB_API_KEY = "~/nixos-secrets/llmhub";
  };
in
{
  home.packages = [ goose ];

  # goose rewrites its config, so it must be a copy rather than a symlink
  home.activation.gooseConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/.config/goose" "$HOME/.local/share/goose" "$HOME/.local/state/goose"
    run cp -r --no-preserve=mode ${../../configs/goose}/. "$HOME/.config/goose"
  '';
}
