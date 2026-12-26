{ config, lib, ... }:
{
  options.dotfiles.claude.enable = lib.mkEnableOption "Claude Code settings" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.claude.enable {
    programs.claude-code = {
      enable = true;
      # Homebrew installs Claude Code, because it updates more often than nixpkgs.
      package = null;
      # Claude Code saves its own changes to settings.json, so it must stay writable.
      mutableSettings = true;
      settings = lib.importJSON ../.claude/settings.json;
      context = builtins.readFile ../.claude/CLAUDE.md;
    };

    home.file.".claude/statusline.sh" = {
      source = ../.claude/statusline.sh;
      executable = true;
    };
  };
}
