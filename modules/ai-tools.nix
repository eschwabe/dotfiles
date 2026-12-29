{
  config,
  lib,
  pkgs,
  ...
}:
let
  homebrew = config.dotfiles.homebrew;
  json5 = pkgs.python3Packages.toPythonApplication pkgs.python3Packages.json5;

  # Adds what is missing from a list in a settings file that the tool also
  # writes to, and leaves the rest of the file alone.
  addToList =
    {
      path,
      key,
      values,
    }:
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs path;
      format = "json";
      empty = "{}";
      reader = "${lib.getExe json5} --as-json";
      staticSettings = pkgs.writeText "${key}.json" (builtins.toJSON { ${key} = values; });
      jqOperation = ''
        ($dynamic.${key} // []) as $existing
        | $dynamic
        | .${key} = $existing + ($static.${key} - $existing)
      '';
    };
in
{
  options.dotfiles.aiTools.enable = lib.mkEnableOption "OpenCode, Pi and Antigravity" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.aiTools.enable {
    dotfiles.homebrew = {
      brews = [
        "opencode"
        "pi-coding-agent"
      ];
      casks = [ "antigravity-cli" ];
    };

    assertions = [
      {
        assertion = !(config.xdg.configFile ? "opencode/opencode.json");
        message = "OpenCode must be able to write to opencode.json. Set programs.opencode.mutableSettings = true.";
      }
    ];

    home.packages = lib.optional (!homebrew.enable) pkgs.opencode;

    programs.pi-coding-agent = {
      enable = true;
      package = if homebrew.enable then null else pkgs.pi-coding-agent;
      # Pi runs npm when it installs a package.
      extraPackages = lib.optional (!homebrew.enable) pkgs.nodejs;
      # Pi saves its own changes to settings.json, so it must stay writable.
      mutableSettings = true;
      settings.packages = [ "git:github.com/eschwabe/skills" ];
    };

    home.activation = {
      # Home Manager would replace the whole list.
      piDefaultTools = lib.hm.dag.entryAfter [ "piCodingAgentMutableSettings" ] (addToList {
        path = "${config.programs.pi-coding-agent.configDir}/settings.json";
        key = "defaultTools";
        values = [ "+codemode" ];
      });

      # Home Manager's writable option passes settings in an environment
      # variable instead, which the OpenCode background service misses if
      # something else started it.
      opencodePlugins = lib.hm.dag.entryAfter [ "linkGeneration" ] (addToList {
        path = "${config.xdg.configHome}/opencode/opencode.json";
        key = "plugins";
        values = [ "github:eschwabe/skills#main" ];
      });

      installAntigravitySkills = lib.mkIf homebrew.enable (
        lib.hm.dag.entryAfter [ "installHomebrewApps" ] ''
          if [[ -x ${homebrew.prefix}/bin/agy && ! -e $HOME/.gemini/config/plugins/eschwabe ]]; then
            run env PATH="${homebrew.prefix}/bin:${lib.makeBinPath [ pkgs.git ]}:/usr/bin:/bin" \
              ${homebrew.prefix}/bin/agy plugin install https://github.com/eschwabe/skills ||
              warnEcho "Could not install the skills in Antigravity. Switch again to retry"
          fi
        ''
      );
    };
  };
}
