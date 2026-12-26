{
  imports = [ ./personal.nix ];

  home.homeDirectory = "/Users/eschwabe";

  home.file.".iterm2-settings/com.googlecode.iterm2.plist".source =
    ../config/iterm2/com.googlecode.iterm2.plist;
}
