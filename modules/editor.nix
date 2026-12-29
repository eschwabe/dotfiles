{
  config,
  lib,
  pkgs,
  ...
}:
let
  tomorrow-theme = pkgs.vimUtils.buildVimPlugin {
    pname = "tomorrow-theme";
    version = "0-unstable-2015-08-13";
    src = pkgs.fetchFromGitHub {
      owner = "chriskempson";
      repo = "tomorrow-theme";
      rev = "ccf6666d888198d341b26b3a99d0bc96500ad503";
      hash = "sha256-G9NOFKP9GX8lKIoHVska6xAY9AKKMenZuVkx0YgfQyA=";
    };
    sourceRoot = "source/vim";
  };

  # Vim loads everything in this folder at startup.
  mkPlugin =
    plugin: lib.nameValuePair ".vim/pack/home-manager/start/${lib.getName plugin}" { source = plugin; };
in
{
  options.dotfiles.editor.enable = lib.mkEnableOption "Vim and line editing settings" // {
    default = true;
  };
  options.dotfiles.editor.vimPlugins = lib.mkOption {
    type = lib.types.listOf lib.types.package;
    default = [ ];
    description = "Vim plugins to install.";
  };

  config = lib.mkIf config.dotfiles.editor.enable {
    dotfiles.editor.vimPlugins = with pkgs.vimPlugins; [
      ale
      auto-pairs
      ctrlp-vim
      emmet-vim
      nerdtree
      tagbar
      tomorrow-theme
      vim-airline
      vim-commentary
      vim-fugitive
      vim-repeat
      vim-sensible
      vim-surround
    ];

    home.packages = [
      pkgs.universal-ctags # Tagbar can't use the ctags that macOS ships.
      pkgs.vim
    ];

    home.file = lib.listToAttrs (map mkPlugin config.dotfiles.editor.vimPlugins) // {
      ".vimrc".source = ../config/vimrc;
      # Recursive, so that ~/.vim itself stays writable for undo files.
      ".vim" = {
        source = ../config/vim;
        recursive = true;
      };
      ".inputrc".source = ../config/inputrc;
      ".editrc".source = ../config/editrc;
    };
  };
}
