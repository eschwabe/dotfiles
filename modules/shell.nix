{
  config,
  lib,
  pkgs,
  ...
}:
let
  brew = "${config.dotfiles.homebrew.prefix}/bin/brew";

  aliases = {
    ls = "ls --color=auto";
    l = "ls -lFh";
    la = "ls -lAFh";
    lr = "ls -tRFh";
    lt = "ls -ltFh";
    ll = "ls -l";
    ldot = "ls -ld .*";
    lS = "ls -1FSsh";
    lart = "ls -1Fcart";
    lrt = "ls -1Fcrt";
    lsr = "ls -lARFh";
    lsn = "ls -1";
    grep = "grep --color=auto";
    fgrep = "fgrep --color=auto";
    egrep = "egrep --color=auto";
    sgrep = "grep -R -n -H -C 5 --exclude-dir={.git,.svn,CVS}";
    t = "tail -f";
    dir = "dir --color=auto";
    vdir = "vdir --color=auto";
  };

  nixBin = "/nix/var/nix/profiles/default/bin";

  # The Nix installer adds this to the shell files in /etc, but macOS updates
  # replace those.
  loadNix = ''
    if [[ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
      . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
    fi
    # The script does nothing if a parent shell ran it, even if PATH was reset.
    if [[ ":$PATH:" != *":${nixBin}:"* ]]; then
      export PATH="${nixBin}:$PATH"
    fi
  '';

  # Fish puts its saved paths first, which can place Homebrew before Nix.
  # Otherwise leave PATH alone, so that project environments stay in front.
  nixBeforeHomebrew = ''
    set -l nix_index (contains -i -- ${config.home.profileDirectory}/bin $PATH)
    set -l brew_index (contains -i -- ${config.dotfiles.homebrew.prefix}/bin $PATH)
    if test -z "$nix_index"; or test -n "$brew_index" -a "$brew_index" -lt "$nix_index"
        fish_add_path --path --move --prepend \
            $HOME/.local/bin \
            ${config.home.profileDirectory}/bin \
            ${nixBin}
    end
  '';
in
{
  options.dotfiles.shell.enable = lib.mkEnableOption "shell settings" // {
    default = true;
  };

  config = lib.mkIf config.dotfiles.shell.enable {
    home.sessionPath = [ "$HOME/.local/bin" ];

    home.file = {
      ".local/bin/dotfiles-color-test".source = ../config/bin/dotfiles-color-test;
      ".local/bin/dotfiles-sort-media".source = ../config/bin/dotfiles-sort-media;
    };

    programs = {
      zsh = {
        enable = true;
        shellAliases = aliases;
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        historySubstringSearch.enable = true;
        history = {
          size = 100000;
          ignoreAllDups = true;
        };

        # Homebrew puts itself first on PATH. Nix has to come before it, so that
        # both platforms run the same versions.
        profileExtra = ''
          ${loadNix}
          if [[ -x ${brew} ]]; then
            eval "$(${brew} shellenv)"
            typeset -U path
            path=("$HOME/.local/bin" "${config.home.profileDirectory}/bin" ${nixBin} $path)
          fi
        '';

        initContent = lib.mkMerge [
          (lib.mkOrder 550 ''
            [[ -d $HOME/.docker/completions ]] && fpath=("$HOME/.docker/completions" $fpath)
          '')
          ''
            for file in "$HOME"/.profile.d/*.sh(N); do
              source "$file"
            done
            unset file
          ''
        ];
      };

      bash = {
        enable = true;
        shellAliases = aliases;
        # macOS ships Bash 3, which rejects some of the default options
        # and the completion loader.
        shellOptions = [ ];
        profileExtra = ''
          ${loadNix}
          if [[ -x ${brew} ]]; then
            eval "$(${brew} shellenv)"
            export PATH="$HOME/.local/bin:${config.home.profileDirectory}/bin:${nixBin}:$PATH"
          fi
        '';
        enableCompletion = lib.mkDefault (!pkgs.stdenv.hostPlatform.isDarwin);
        initExtra = ''
          for option in histappend nocaseglob cdspell autocd globstar; do
            shopt -s "$option" 2> /dev/null
          done

          for file in "$HOME"/.profile.d/*.sh; do
            [ -r "$file" ] && source "$file"
          done
          unset option file
        '';
      };

      fish = {
        enable = true;
        shellInit = nixBeforeHomebrew;
        interactiveShellInit = ''
          if test -d ${config.dotfiles.homebrew.prefix}/bin
              fish_add_path --path --append ${config.dotfiles.homebrew.prefix}/bin
          end
          if test -r $HOME/.config/fish/config.local.fish
              source $HOME/.config/fish/config.local.fish
          end

          # The local file can save paths, which rebuilds PATH.
          ${nixBeforeHomebrew}
        '';
      };

      bat.enable = true;
      fd = {
        enable = true;
        hidden = true;
        ignores = [ ".git/" ];
      };
      fzf = {
        enable = true;
        defaultCommand = "fd --type f --hidden";
        fileWidget = {
          command = "fd --type f --hidden";
          options = [ "--preview 'bat --color=always --style=numbers --line-range=:500 {}'" ];
        };
        changeDirWidget.command = "fd --type d --hidden";
      };
      zoxide.enable = true;
      mise = {
        enable = true;
        # Keeps config.toml writable, so that `mise use --global` works for tools
        # not listed here.
        mutableSettings = true;
        globalConfig = {
          tools = {
            python = "latest";
            rust = "latest";
          };
          # Without this, the defaults above override a project's
          # .python-version and rust-toolchain.toml.
          settings.idiomatic_version_file_enable_tools = [
            "python"
            "rust"
          ];
        };
      };
      starship = {
        enable = true;
        settings = lib.importTOML ../config/starship.toml;
      };
    };
  };
}
