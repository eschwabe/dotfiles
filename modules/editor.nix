{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.dotfiles.editor.enable = lib.mkEnableOption "Vim and line editing settings" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.editor.enable {
    home.packages = [ pkgs.vim ];

    home.file = {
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
