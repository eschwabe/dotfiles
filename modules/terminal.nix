{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.dotfiles.terminal.enable = lib.mkEnableOption "Ghostty settings" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.terminal.enable {
    programs.ghostty = {
      enable = true;
      # Installed by Homebrew on macOS and by the distribution on Linux, where a
      # Nix build can't use the system's graphics drivers.
      package = null;
      systemd.enable = false;
      settings = {
        font-family = "Fira Code";
        font-size = 14;
        theme = "Ghostty Default Style Dark";
        window-decoration = "auto";
        window-save-state = "always";
        shell-integration = "detect";
        shell-integration-features = true;
        click-repeat-interval = 500;
        auto-update-channel = "stable";
        keybind = [ "global:ctrl+alt+backquote=toggle_quick_terminal" ];
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        command = "/bin/zsh";
        font-thicken = true;
        font-thicken-strength = 1;
      };
    };
  };
}
