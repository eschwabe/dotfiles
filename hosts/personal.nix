{ config, pkgs, ... }:
let
  checkout = "${config.home.homeDirectory}/Repos/dotfiles";
  configuration = if pkgs.stdenv.hostPlatform.isDarwin then "macos" else "linux";
  switch = "home-manager switch -b backup --flake '${checkout}#${configuration}'";
in
{
  home.username = "eschwabe";

  home.shellAliases = {
    nix-home-switch = switch;
    nix-home-update = "git -C ${checkout} switch master && git -C ${checkout} pull --ff-only && ${switch}";
  };

  # Not in the shared settings, because a work device shouldn't trust these.
  programs.claude-code.settings.autoMode.environment = [
    "$defaults"
    "Source control: github.com/eschwabe and all repos under it"
    "Repository visibility: github.com/eschwabe/dotfiles and github.com/eschwabe/skills are public"
  ];

  # Holds the git name and email, which stay out of this public repository.
  programs.git.includes = [ { path = "~/.config/git/config.local"; } ];
}
