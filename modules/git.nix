{
  config,
  lib,
  pkgs,
  ...
}:
let
  prettyLog = "%C(yellow)%h%Cred%d\\ %Creset%s%Cblue\\ [%cn]";
  prettyDatedLog = "%C(yellow)%h\\ %ad%Cred%d\\ %Creset%s%Cblue\\ [%cn]";
in
{
  options.dotfiles.git.enable = lib.mkEnableOption "git settings" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.git.enable {
    programs.delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        line-numbers = true;
        navigate = true;
      };
    };

    programs.gh = {
      enable = true;
      # Each device chooses its own credential helper.
      gitCredentialHelper.enable = false;
      settings = {
        git_protocol = "https";
        aliases.co = "pr checkout";
      };
    };

    programs.git = {
      enable = true;
      lfs.enable = true;
      # Claude Code otherwise adds these to the ignore file itself.
      ignores = [
        "**/.claude/settings.local.json"
        "**/.claude/.cc-writes/"
      ];
      settings = {
        alias = {
          br = "branch";
          ci = "commit";
          cl = "clone";
          co = "checkout";
          lt = "describe --tags --abbrev=0";
          st = "status -s";
          ls = ''log --pretty=format:"${prettyLog}" --decorate'';
          ll = ''log --pretty=format:"${prettyLog}" --decorate --numstat'';
          lds = ''log --pretty=format:"${prettyDatedLog}" --decorate --date=short'';
          sl = "stash list";
          sa = "stash apply";
          ss = "stash save";
        };
        branch.sort = "-committerdate";
        color = {
          ui = "auto";
          interactive = "auto";
        };
        column.ui = "auto";
        commit.verbose = true;
        core = {
          editor = lib.mkDefault "code --wait --new-window";
          ignorecase = false;
          legacyheaders = false;
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          # The Nix build of git uses its own ssh, which can't read passphrases
          # from the macOS keychain.
          sshCommand = lib.mkDefault "/usr/bin/ssh";
        };
        credential = {
          "https://dev.azure.com".useHttpPath = true;
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          helper = lib.mkDefault "osxkeychain";
        };
        diff = {
          algorithm = "histogram";
          colorMoved = "plain";
          mnemonicPrefix = true;
          renames = true;
          tool = "vscode";
        };
        difftool.vscode.cmd = ''code --wait --diff "$LOCAL" "$REMOTE"'';
        fetch = {
          all = true;
          prune = true;
          pruneTags = true;
        };
        format.numbered = "auto";
        help.autocorrect = "prompt";
        init.defaultBranch = "main";
        log.decorate = "short";
        merge.tool = "vscode";
        mergetool.vscode.cmd = ''code --wait "$MERGED"'';
        pager = {
          show-branch = true;
          status = false;
        };
        pull.ff = "only";
        push = {
          autoSetupRemote = true;
          default = "simple";
          followTags = true;
        };
        rebase = {
          autoSquash = true;
          autoStash = true;
          updateRefs = true;
        };
        repack.usedeltabaseoffset = true;
        rerere = {
          autoupdate = true;
          enabled = true;
        };
        tag.sort = "version:refname";
      };
    };
  };
}
