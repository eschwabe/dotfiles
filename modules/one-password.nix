{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  agent =
    if isDarwin then
      "Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
    else
      ".1password/agent.sock";
  signer =
    if isDarwin then
      "/Applications/1Password.app/Contents/MacOS/op-ssh-sign"
    else
      "/opt/1Password/op-ssh-sign";
in
{
  # Off by default, because it needs the 1Password app, which servers don't have.
  options.dotfiles.onePassword.enable = lib.mkEnableOption "SSH keys and commit signing from 1Password";

  config = lib.mkIf config.dotfiles.onePassword.enable {
    # Leaves the usual agent in place while the one in 1Password is off.
    programs.ssh.settings.one-password = {
      header = ''Match exec "test -S '%d/${agent}'"'';
      IdentityAgent = ''"~/${agent}"'';
    };

    # Signing starts once ~/.config/git/config.local sets user.signingKey and
    # commit.gpgSign. Turning it on here would make commits fail without a key.
    programs.git.signing = {
      format = "ssh";
      inherit signer;
    };
  };
}
