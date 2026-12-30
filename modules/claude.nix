{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.dotfiles.claude.enable = lib.mkEnableOption "Claude Code settings" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.claude.enable {
    programs.claude-code = {
      enable = true;
      # Installed separately, because it updates more often than nixpkgs.
      package = null;
      # Claude Code saves its own changes to settings.json, so it must stay writable.
      mutableSettings = true;
      settings = lib.mkMerge [
        (lib.importJSON ../.claude/settings.json)
        # Not in the file, which also applies to sessions in this repository on
        # machines without the sandbox's packages.
        { sandbox.failIfUnavailable = true; }
        # Switching keeps settings that a profile leaves out, so this clears what
        # a previous profile trusted.
        { autoMode.environment = lib.mkDefault [ "$defaults" ]; }
        # The macOS sandbox blocks the service that gh uses to verify TLS
        # certificates.
        (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
          sandbox.excludedCommands = [ "gh *" ];
        })
      ];
      context = builtins.readFile ../.claude/CLAUDE.md;
    };

    # Claude Code's sandbox needs these on Linux.
    home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      pkgs.bubblewrap
      pkgs.socat
    ];

    home.file.".claude/statusline.sh" = {
      source = ../.claude/statusline.sh;
      executable = true;
    };
  };
}
