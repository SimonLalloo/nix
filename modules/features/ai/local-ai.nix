{ self, ... }:
let
  port = "8080";
  contextSize = 65536;

  # Names are what OpenCode's /models shows; values are llama-server flags
  models = rec {
    # Default, best quality. The 11.5 GB lookup table is read from SSD
    qwen4 = {
      hf-repo = "unsloth/Qwen4-35B-A3B-GGUF:UD-IQ4_XS";
      load-mode = "mmap";
      lazy-mode = "on";
      override-tensor = "per_layer_token_embd=CPU";
      spec-type = "draft-mtp";
      spec-draft-n-max = 2;
      temp = 1.0;
      top-p = 0.95;
      top-k = 20;
      min-p = 0.0;
    };
    # Same model without thinking, so far fewer tokens per answer
    qwen4-fast = qwen4 // {
      reasoning = "off";
      temp = 0.7;
      top-p = 0.8;
      presence-penalty = 1.5;
    };
  };

  localAiModule =
    { pkgs, ... }:
    {
      environment.systemPackages = with self.packages.${pkgs.stdenv.hostPlatform.system}; [
        llmServe
        myOpencode
      ];
    };
in
{
  perSystem =
    { pkgs, lib, ... }:
    let
      modelsPreset = pkgs.writeText "models.ini" (
        lib.generators.toINI { } (
          {
            "*" = {
              ctx-size = contextSize;
              parallel = 1;
              no-mmproj = true;
            };
          }
          // models
        )
      );

      opencodeConfig = pkgs.writeText "opencode.json" (
        builtins.toJSON {
          "$schema" = "https://opencode.ai/config.json";
          model = "local/qwen4-fast";
          update = "disable";

          providers.local = {
            name = "llama.cpp";
            package = "@opencode/ai/providers/openai-compatible";
            settings.baseURL = "http://127.0.0.1:${port}/v1";
            models = lib.mapAttrs (name: _: {
              modelID = name;
              capabilities = {
                tools = true;
                input = [ "text" ];
                output = [ "text" ];
              };
              limit = {
                context = contextSize;
                output = 16384;
              };
            }) models;
          };

          # Local only: hide every hosted provider
          policies = [
            {
              action = "provider.use";
              resource = "*";
              effect = "deny";
            }
            {
              action = "provider.use";
              resource = "local";
              effect = "allow";
            }
          ];

          # OpenCode allows everything by default
          permissions =
            map
              (action: {
                inherit action;
                resource = "*";
                effect = "ask";
              })
              [
                "edit"
                "shell"
                "external_directory"
              ];
        }
      );
    in
    {
      # Loads one model at a time, on request. First use of a model downloads it
      # to ~/.cache. Ctrl-C frees the memory.
      packages.llmServe = pkgs.writeShellApplication {
        name = "llm-serve";
        runtimeInputs = [ pkgs.llama-cpp ];
        text = ''
          exec llama-server \
            --models-preset ${modelsPreset} --models-max 1 \
            --port ${port} \
            "$@"
        '';
      };

      packages.myOpencode = pkgs.symlinkJoin {
        name = "opencode";
        paths = [ pkgs.opencode ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/opencode --set OPENCODE_CONFIG ${opencodeConfig}
        '';
      };
    };

  flake.nixosModules.localAi = localAiModule;
  flake.darwinModules.localAi = localAiModule;
}
