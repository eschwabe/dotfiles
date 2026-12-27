{ lib, ... }:
{
  imports = [ ./personal.nix ];

  home.homeDirectory = "/Users/eschwabe";

  home.file.".iterm2-settings/com.googlecode.iterm2.plist".source =
    ../config/iterm2/com.googlecode.iterm2.plist;

  # This device keeps its own Claude Code permissions, and another app edits
  # its status line script.
  programs.claude-code.settings = lib.mkForce { };
  home.file.".claude/statusline.sh".enable = false;
}
