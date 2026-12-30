{ lib, pkgs, ... }:
{
  imports = [
    ./ai-tools.nix
    ./claude.nix
    ./cleanup.nix
    ./editor.nix
    ./git.nix
    ./homebrew.nix
    ./macos.nix
    ./neovim.nix
    ./one-password.nix
    ./packages.nix
    ./security-tools.nix
    ./shell.nix
    ./ssh.nix
    ./terminal.nix
    ./vscode.nix
  ];

  home.stateVersion = lib.mkDefault "26.11";
  programs.home-manager.enable = true;

  # The commands in the README need these after the first switch.
  nix.package = lib.mkDefault pkgs.nix;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Without this, a profile that writes a whole file managed here, such as
  # .zshrc, silently replaces it instead of failing the build.
  home.fileOverlapResolution = "error";
}
