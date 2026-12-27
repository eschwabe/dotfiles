{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.dotfiles.packages.enable = lib.mkEnableOption "shared command-line tools" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.packages.enable {
    home.packages = with pkgs; [
      aria2
      coreutils
      duckdb
      exiftool
      findutils
      gh
      gnugrep
      gnupg
      imagemagick
      jq
      moreutils
      ncdu
      p7zip
      pigz
      pre-commit
      pv
      rename
      ripgrep
      rlwrap
      tree
      uv
      xz
    ];
  };
}
