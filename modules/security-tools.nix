{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.dotfiles.securityTools.enable = lib.mkEnableOption "security and CTF tools" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.securityTools.enable {
    home.packages =
      with pkgs;
      [
        aircrack-ng
        bfg-repo-cleaner
        binwalk
        dex2jar
        dns2tcp
        fcrackzip
        foremost
        john
        knock
        netpbm
        nmap
        pngcheck
        socat
        sqlmap
        tcpflow
        tcpreplay
        thc-hydra
        xpdf
      ]
      ++ lib.optionals stdenv.hostPlatform.isLinux [ ucspi-tcp ];

    # binutils comes from Homebrew because it keeps the tools off PATH there.
    # The Nix package would shadow Apple's linker.
    dotfiles.homebrew.brews = [
      "binutils"
      "cifer"
      "ucspi-tcp"
    ];
  };
}
