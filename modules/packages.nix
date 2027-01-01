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
    programs.gh = {
      enable = true;
      # Each device chooses its own credential helper.
      gitCredentialHelper.enable = false;
      settings = {
        git_protocol = "https";
        aliases.co = "pr checkout";
      };
    };

    home.packages =
      with pkgs;
      [
        aria2
        coreutils
        exiftool
        findutils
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
      ]
      # Homebrew has newer releases of these. Its DuckDB writes files that this
      # one can't open.
      ++ lib.optionals (!config.dotfiles.homebrew.enable) [
        d2
        duckdb
      ];
  };
}
