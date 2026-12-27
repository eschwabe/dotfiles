{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
in
{
  options.dotfiles.ssh.enable = lib.mkEnableOption "SSH client settings" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.ssh.enable {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      # Only Apple's ssh knows UseKeychain. Others read every host's block and
      # would reject the file, so this has to come before all of them.
      extraOptionOverrides = lib.mkIf isDarwin { IgnoreUnknown = "UseKeychain"; };
      settings = {
        # Trusts a host on first use and refuses to connect if its key changes.
        "*".StrictHostKeyChecking = lib.mkDefault "accept-new";
        "github.com" = {
          AddKeysToAgent = "yes";
        }
        // lib.optionalAttrs isDarwin {
          UseKeychain = "yes";
        };
      };
    };
  };
}
