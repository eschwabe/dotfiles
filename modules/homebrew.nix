{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.dotfiles.homebrew;
  inherit (pkgs.stdenv.hostPlatform) isDarwin;

  mkNames =
    description:
    lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      # Profiles can list the same name, so merge them into one entry.
      apply = names: lib.naturalSort (lib.unique names);
      inherit description;
    };

  brewfile = pkgs.writeText "Brewfile" (
    lib.concatMapStrings (line: line + "\n") (
      map (name: ''tap "${name}", trusted: true'') cfg.taps
      ++ map (name: ''brew "${name}"'') cfg.brews
      ++ map (name: ''cask "${name}"'') cfg.casks
    )
  );

  duplicates = lib.intersectLists cfg.brews (lib.unique (map lib.getName config.home.packages));
in
{
  options.dotfiles.homebrew = {
    enable = lib.mkEnableOption "Homebrew apps" // {
      default = isDarwin;
      defaultText = lib.literalExpression "pkgs.stdenv.hostPlatform.isDarwin";
    };
    prefix = lib.mkOption {
      type = lib.types.str;
      default = "/opt/homebrew";
      description = "Directory Homebrew is installed in.";
    };
    taps = mkNames "Third-party sources to add and trust.";
    brews = mkNames "Command-line tools to install.";
    casks = mkNames "Apps and fonts to install.";
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = duplicates == [ ];
        message = "Listed under both Nix and Homebrew: ${lib.concatStringsSep ", " duplicates}";
      }
    ];

    dotfiles.homebrew = {
      brews = [
        "aider"
        "llm"
        "opencode"
      ];
      casks = [
        "1password"
        "caffeine"
        "claude"
        "claude-code"
        "copilot-cli"
        "devtoys"
        "docker-desktop"
        "font-fira-code"
        "ghostty"
        "git-credential-manager"
        "google-chrome"
        "linearmouse"
        "logi-options+"
        "maccy"
        "rectangle"
        "topnotch"
        "utm"
        "visual-studio-code"
        "visual-studio-code@insiders"
        "zed"
      ];
    };

    xdg.configFile."homebrew/Brewfile".source = brewfile;
    home.sessionVariables.HOMEBREW_BUNDLE_FILE_GLOBAL = "${config.xdg.configHome}/homebrew/Brewfile";

    # Installs what is missing and never upgrades or removes anything. A failed
    # app must not block the rest of the configuration.
    home.activation.installHomebrewApps = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      if [[ ! -x ${cfg.prefix}/bin/brew ]]; then
        warnEcho "Homebrew is not installed in ${cfg.prefix}, so its apps were skipped"
      elif ! run env PATH="${cfg.prefix}/bin:/usr/bin:/bin:/usr/sbin:/sbin" HOMEBREW_NO_AUTO_UPDATE=1 \
        ${cfg.prefix}/bin/brew bundle install --no-upgrade --file=${brewfile}; then
        warnEcho "Some Homebrew apps were not installed. Run 'brew bundle --global' to retry"
      fi
    '';
  };
}
