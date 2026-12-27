{
  home.username = "eschwabe";

  # Holds the git name and email, which stay out of this public repository.
  programs.git.includes = [ { path = "~/.config/git/config.local"; } ];
}
