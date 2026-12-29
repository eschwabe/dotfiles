{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.dotfiles.editor.enable = lib.mkEnableOption "Neovim and line editing settings" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.editor.enable {
    programs.neovim = {
      enable = true;
      viAlias = true;
      vimAlias = true;
      vimdiffAlias = true;

      plugins = with pkgs.vimPlugins; [
        fzf-lua
        gitsigns-nvim
        mini-nvim
        nvim-lspconfig
        (nvim-treesitter.withPlugins (
          grammars: with grammars; [
            bash
            c
            cpp
            css
            diff
            dockerfile
            fish
            gitcommit
            html
            javascript
            json
            lua
            make
            markdown
            markdown_inline
            nix
            python
            rust
            toml
            tsx
            typescript
            vim
            vimdoc
            yaml
          ]
        ))
        vim-fugitive
        vim-repeat
        vim-surround
      ];

      # Only Neovim sees these, and it prefers versions already on PATH.
      extraPackages = with pkgs; [
        bash-language-server
        nixd
        nixfmt
        pyright
        ruff
        shellcheck
      ];

      # rustup puts a rust-analyzer on PATH that fails unless its component is
      # installed, so use the Nix one by its full path.
      initLua = ''
        vim.lsp.config("rust_analyzer", { cmd = { "${lib.getExe pkgs.rust-analyzer}" } })
      ''
      + builtins.readFile ../config/nvim/init.lua;
    };

    home.file = {
      ".inputrc".source = ../config/inputrc;
      ".editrc".source = ../config/editrc;
    };
  };
}
