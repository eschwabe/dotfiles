{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.dotfiles.vscode;
  candidates =
    if pkgs.stdenv.hostPlatform.isDarwin then
      [ "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" ]
    else
      [
        "/usr/bin/code"
        "/snap/bin/code"
      ];
in
{
  options.dotfiles.vscode.enable = lib.mkEnableOption "VS Code settings" // {
    default = true;
  };
  options.dotfiles.vscode.extensions = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "VS Code extensions to install from the Marketplace.";
  };

  config = lib.mkIf cfg.enable {
    # Extensions that these install themselves are left out.
    dotfiles.vscode.extensions = [
      "anthropic.claude-code"
      "d2lang.d2lang"
      "github.vscode-pull-request-github"
      "ms-azuretools.vscode-docker"
      "ms-python.python"
      "ms-vscode-remote.remote-containers"
      "ms-vscode-remote.remote-ssh"
    ];

    # Installs what is missing and never upgrades or removes anything. VS Code
    # updates extensions itself, which it can't do for ones installed by Nix.
    home.activation.installVscodeExtensions = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      (
        PATH="/usr/bin:/bin:$PATH"
        code=
        for candidate in ${lib.escapeShellArgs candidates}; do
          if [[ -x $candidate ]]; then
            code=$candidate
            break
          fi
        done
        if [[ -z $code ]]; then
          warnEcho "VS Code is not installed, so its extensions were skipped"
        elif ! installed=$("$code" --list-extensions); then
          warnEcho "Could not list the VS Code extensions, so none were installed"
        else
          for extension in ${lib.escapeShellArgs (lib.unique cfg.extensions)}; do
            if ! grep -Fxiq -- "$extension" <<< "$installed"; then
              run "$code" --install-extension "$extension" ||
                warnEcho "Could not install the VS Code extension $extension"
            fi
          done
        fi
      )
    '';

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
        };
      };
    };
  };
}
