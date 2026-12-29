{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.dotfiles.cleanup.enable = lib.mkEnableOption "weekly removal of old Nix packages" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.cleanup.enable {
    nix.gc = {
      automatic = true;
      dates = "weekly";
      # Older configurations can't be rolled back to after this.
      options = "--delete-older-than 30d";
    };

    # Home Manager passes the options to launchd as a single argument, which
    # nix-collect-garbage rejects.
    launchd.agents.nix-gc.config.ProgramArguments = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
      lib.mkForce (
        [ "${config.nix.package}/bin/nix-collect-garbage" ] ++ lib.splitString " " config.nix.gc.options
      )
    );
  };
}
