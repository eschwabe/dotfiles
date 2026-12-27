{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.dotfiles.ssh.enable = lib.mkEnableOption "SSH client settings" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.ssh.enable {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        # Trusts a host on first use and refuses to connect if its key changes.
        "*".StrictHostKeyChecking = lib.mkDefault "accept-new";
        "github.com" = {
          AddKeysToAgent = "yes";
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          # Only Apple's ssh knows UseKeychain; others would reject the file.
          IgnoreUnknown = "UseKeychain";
          UseKeychain = "yes";
        };
      };
    };
  };
}
