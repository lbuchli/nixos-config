{pkgs, ...}: pkgs.symlinkJoin {
  name = "goose-nono";
  paths = with pkgs; [ nono goose-cli ];
  nativeBuildInputs = [ pkgs.makeWrapper ];
  postBuild = ''
    wrapProgram $out/bin/goose \
      --run 'export LLMHUB_API_KEY="$(cat ~/nixos-secrets/llmhub)"' \
      --run 'exec ${pkgs.nono}/bin/nono run \
        --profile nolabs-ai/goose \
        --allow /nix \
        --allow /tmp \
        --allow /dev/shm \
        --allow ~/.ghc-wasm/ \
        --allow ~/.cache \
        --allow ~/.config/goose \
        --allow ~/.local/share/goose \
        --allow ~/.local/state/goose \
        -- ${pkgs.goose-cli}/bin/goose "$@"'
  '';
}
