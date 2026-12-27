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
      settings = lib.importJSON ../.claude/settings.json;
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
