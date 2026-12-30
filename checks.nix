{
  lib,
  mkHome,
  system,
}:
let
  profile =
    extra:
    mkHome {
      inherit system;
      modules = [
        ./templates/private-profile/profile.nix
        extra
      ];
    };
  combined = profile { };
  inherit (combined) pkgs;

  mustFail =
    name: extra:
    let
      result = builtins.tryEval (profile extra).activationPackage.drvPath;
    in
    pkgs.runCommand "rejects-${name}" { } (
      if result.success then "echo 'The build accepted a conflict: ${name}' >&2; exit 1" else "touch $out"
    );

  # Without the security tools, whose Linux and Mac lists overlap.
  withHomebrew = {
    dotfiles.homebrew.enable = lib.mkForce true;
    dotfiles.securityTools.enable = false;
  };
in
{
  private-profile = combined.activationPackage;

  accepts-homebrew = (profile withHomebrew).activationPackage;

  rejects-different-values = mustFail "different-values" {
    programs.git.settings.push.default = "current";
  };

  rejects-nix-and-homebrew-duplicate = mustFail "nix-and-homebrew-duplicate" {
    imports = [ withHomebrew ];
    dotfiles.homebrew.brews = [ "ripgrep" ];
  };

  rejects-homebrew-name-for-nix-tool = mustFail "homebrew-name-for-nix-tool" {
    imports = [ withHomebrew ];
    dotfiles.homebrew.brews = [ "grep" ];
  };

  rejects-nix-and-cask-duplicate = mustFail "nix-and-cask-duplicate" {
    imports = [ withHomebrew ];
    home.packages = [ pkgs.git-credential-manager ];
  };

  rejects-replaced-file = pkgs.testers.testBuildFailure (
    (profile { home.file.".zshrc".text = "replaced"; }).config.home-files
  );

  shell-syntax = pkgs.runCommand "shell-syntax" { } ''
    cd ${combined.config.home-files}
    ${pkgs.zsh}/bin/zsh -n .zshrc
    ${pkgs.zsh}/bin/zsh -n .zprofile
    ${pkgs.bash}/bin/bash -n .bashrc
    HOME=$TMPDIR ${pkgs.fish}/bin/fish -n .config/fish/config.fish
    touch $out
  '';

  vim-plugins = pkgs.runCommand "vim-plugins" { } ''
    export HOME=$TMPDIR LANG=C.UTF-8
    cp -rL ${combined.config.home-files}/.vim ${combined.config.home-files}/.vimrc $HOME
    chmod -R u+w $HOME
    ${pkgs.vim}/bin/vim -N -u $HOME/.vimrc -es \
      -c 'if g:colors_name !=# "Tomorrow-Night" | cquit | endif' \
      -c 'for name in ["ALELint", "CtrlP", "Git", "NERDTreeToggle", "TagbarToggle"] | if exists(":" . name) != 2 | cquit | endif | endfor' \
      -c 'qall!'
    touch $out
  '';
}
