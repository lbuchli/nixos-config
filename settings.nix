{ hostname }: (builtins.mapAttrs
  (name: config: config.${hostname} or config.default)
{
  hasVirtualization = { default = false; ifs = true; };
  hasProprietaryNvidiaDrivers = { default = false; ifs = true; };
  usesZramSwap = { default = true; };
  hasDemoUser = { default = false; dubbo = true; };
  llmhubModels = { default = [ "best-code" "best-chat" "best-reasoning" "Qwen3.8-Flash-Next" ]; ifs = [ "best-code" "best-chat" "best-reasoning" "Qwen3.8-Flash-Next" "claude" ]; };
  llamaCppPreset = {
    default = "";
    ifs = ''
    [Flint-1.1]
    hf-repo = unsloth/flint-v1.1-GGUF
    hf-file = flint-v1.1-UD-Q2_K_XL.gguf
    alias = unsloth/flint-v1.1-GGUF
    temp = 1.0
    repeat-penalty = 1.05
    top-p = 0.95
    top-k = 20
    ctx-size = 256000
    '';
  };
})
