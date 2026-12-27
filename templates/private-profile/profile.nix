{ pkgs, ... }:
{
  home.username = "me";
  home.homeDirectory = "/Users/me";

  programs.git.settings.user = {
    name = "My Name";
    email = "me@example.com";
  };
  programs.ssh.settings."*.example.com".User = "me";
  programs.zsh.shellAliases.k = "kubectl";

  home.packages = [ pkgs.kubectl ];
  dotfiles.homebrew.casks = [ "slack" ];

  xdg.configFile."example-tool/config.yaml".source = ./files/example-tool.yaml;
}
