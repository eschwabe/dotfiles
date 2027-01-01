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

  neovim =
    let
      check = pkgs.writeText "check.lua" ''
        assert(vim.g.colors_name == "tomorrow-night", "init.lua did not finish")
        for _, command in ipairs({ "FzfLua", "Git", "Gitsigns" }) do
          assert(vim.fn.exists(":" .. command) == 2, "missing command " .. command)
        end
        for _, server in ipairs({ "bashls", "nixd", "pyright", "ruff", "rust_analyzer" }) do
          assert(vim.lsp.is_enabled(server), server .. " is not enabled")
          local command = vim.lsp.config[server].cmd[1]
          assert(vim.fn.executable(command) == 1, "missing language server " .. command)
        end
        vim.cmd.edit("example.py")
        assert(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()], "no syntax tree")
        vim.cmd.edit("example.d2")
        assert(vim.fn.exists(":D2Preview") == 2, "missing command D2Preview")
        assert(vim.b.current_syntax == "d2", "no D2 highlighting")
      '';
    in
    pkgs.runCommand "neovim" { nativeBuildInputs = [ pkgs.git ]; } ''
      export HOME=$TMPDIR LANG=C.UTF-8
      cp -rL ${combined.config.home-files}/.config ${combined.config.home-files}/.local $HOME
      chmod -R u+w $HOME
      cd $HOME
      ${lib.getExe combined.config.programs.neovim.finalPackage} --headless \
        -c 'lua local ok, err = pcall(dofile, "${check}"); if not ok then print(err); vim.cmd.cquit() end' \
        -c 'qall!' 2> errors || failed=1
      if [[ -n ''${failed:-} || -s errors ]]; then
        cat errors >&2
        exit 1
      fi
      touch $out
    '';
}
