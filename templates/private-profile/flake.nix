{
  description = "Private profile on top of the public dotfiles";

  inputs.dotfiles.url = "github:eschwabe/dotfiles";

  outputs =
    { dotfiles, ... }:
    {
      homeConfigurations.default = dotfiles.lib.mkHome {
        system = "aarch64-darwin";
        modules = [ ./profile.nix ];
      };
    };
}
