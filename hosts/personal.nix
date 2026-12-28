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

  # Holds the git name and email, which stay out of this public repository.
  programs.git.includes = [ { path = "~/.config/git/config.local"; } ];
}
