{ config, pkgs, ... }:

let
    skills = pkgs.stdenvNoCC.mkDerivation {
        name = "opencode-skills";
        src = ./assets/skills;
        installPhase = "cp -r --no-preserve=mode,ownership $src $out";
    };
in
{
    xdg.configFile."opencode/skills".source = skills;
    programs.opencode = {
        enable = true;
        settings = {
            plugin = [ "opencode-models-discovery-wz@latest" ];
            provider = {
                llamacpp = {
                    npm = "@ai-sdk/openai-compatible";
                    name = "Local llama.cpp";
                    options = {
                        baseURL = "http://localhost:1147/v1";
                    };
                    models = {
                        "unsloth/Qwen4-35B-A3B-GGUF:UD-IQ4_XS" = {
                            name = "Qwen4 35B A3B (local)";
                        };
                    };
                };
            };
            permission = {
                external_directory = {
                  "${config.home.homeDirectory}/.dotfiles/**" = "allow";
                  "*" = "deny";
                };
            };
        };
        cli = {
            keybinds = {
                messages_page_up = "ctrl+u";
                messages_page_down = "ctrl+d";
            };
        };
    };
}
