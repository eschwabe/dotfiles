{ config, lib, ... }:
{
  options.dotfiles.editor.enable = lib.mkEnableOption "line editing settings" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.editor.enable {
    home.file = {
      ".inputrc".source = ../config/inputrc;
      ".editrc".source = ../config/editrc;
    };
  };
}
