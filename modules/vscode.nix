{ config, lib, ... }:
{
  options.dotfiles.vscode.enable = lib.mkEnableOption "VS Code settings" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.vscode.enable {
    programs.vscode = {
      enable = true;
      # Installed by hand.
      package = null;
      profiles.default = {
        # VS Code saves its own changes to settings.json, so it must stay writable.
        mutableUserSettings = true;
        userSettings = {
          "chat.editor.fontSize" = 13;
          "chat.viewSessions.orientation" = "stacked";
          "claudeCode.preferredLocation" = "panel";
          "debug.onTaskErrors" = "abort";
          "diffEditor.ignoreTrimWhitespace" = true;
          "diffEditor.renderSideBySide" = false;
          "editor.accessibilitySupport" = "off";
          "editor.fontSize" = 14;
          "explorer.confirmDragAndDrop" = false;
          "git.confirmSync" = false;
          "git.openRepositoryInParentFolders" = "never";
          "github.copilot.nextEditSuggestions.enabled" = true;
          "security.workspace.trust.untrustedFiles" = "open";
        };
      };
    };
  };
}
