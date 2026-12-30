{
  config,
  lib,
  pkgs,
  ...
}:
let
  homebrew = config.dotfiles.homebrew;
  json5 = pkgs.python3Packages.toPythonApplication pkgs.python3Packages.json5;

  # Sets the given values in a settings file that the tool also writes to.
  # Lists get the entries they are missing and keep the others.
  mergeSettings =
    path: settings:
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs path;
      format = "json";
      empty = "{}";
      reader = "${lib.getExe json5} --as-json";
      staticSettings = pkgs.writeText "ai-tool-settings.json" (builtins.toJSON settings);
      jqOperation = ''
        reduce ($static | to_entries[]) as {$key, $value} ($dynamic;
          if $value | type == "array" then
            (.[$key] // []) as $existing | .[$key] = $existing + ($value - $existing)
          else .[$key] = $value end)
      '';
    };
in
{
  options.dotfiles.aiTools.enable = lib.mkEnableOption "OpenCode, Pi and Antigravity" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.aiTools.enable {
    # Pi and Antigravity are installed by hand, because the Nix and Homebrew
    # packages turn off their own updates.
    dotfiles.homebrew.brews = [ "opencode" ];

    # The OpenCode installer puts it here.
    home.sessionPath = lib.optional (!homebrew.enable) "$HOME/.opencode/bin";

    assertions = [
      {
        assertion = !(config.xdg.configFile ? "opencode/opencode.json");
        message = "OpenCode must be able to write to opencode.json. Set programs.opencode.mutableSettings = true.";
      }
    ];

    programs.pi-coding-agent = {
      enable = true;
      package = null;
      # Pi saves its own changes to settings.json, so it must stay writable.
      mutableSettings = true;
      settings.packages = [ "git:github.com/eschwabe/skills" ];
    };

    home.activation = {
      # Home Manager would replace the whole list.
      piDefaultTools = lib.hm.dag.entryAfter [ "piCodingAgentMutableSettings" ] (
        mergeSettings "${config.programs.pi-coding-agent.configDir}/settings.json" {
          defaultTools = [ "+codemode" ];
        }
      );

      # Home Manager's writable option passes settings in an environment
      # variable instead, which the OpenCode background service misses if
      # something else started it.
      opencodeSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] (
        mergeSettings "${config.xdg.configHome}/opencode/opencode.json" {
          plugins = [ "github:eschwabe/skills#main" ];
          # Also upgrades the Homebrew package.
          update = "auto";
        }
      );

      installAntigravitySkills = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        agy=$HOME/.local/bin/agy
        if [[ -x $agy && ! -e $HOME/.gemini/config/plugins/eschwabe ]]; then
          run env PATH="${lib.makeBinPath [ pkgs.git ]}:/usr/bin:/bin" \
            "$agy" plugin install https://github.com/eschwabe/skills ||
            warnEcho "Could not install the skills in Antigravity. Switch again to retry"
        fi
      '';
    };
  };
}
