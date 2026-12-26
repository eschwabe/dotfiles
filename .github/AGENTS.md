# AGENTS.md

Guidance for coding agents working in this repository.

## Overview

Personal configuration for macOS and Linux: zsh, bash, fish, vim, git, Ghostty, iTerm2, starship and Claude Code. The repository is a bare git repo whose work tree is `$HOME`, so every path here is a path in the home directory.

## Before adding files

- Anything in the root lands directly in `$HOME`. Repository-only files, such as this one, the README, the license and CI, go in `.github/`.
- Don't add an `AGENTS.md` or `CLAUDE.md` to the root. Coding agents would load it for every project under the home directory.
- `.claude/CLAUDE.md` holds the owner's personal instructions for all projects, not documentation of this repository.
- The repository is public. Keep names, tokens and machine-specific settings out of it; `.gitconfig.example` shows how a private git config is included.

## Layout

- `.zshrc` sources every file in `.config/zsh/`. Files in `.config/zsh-disabled/` are kept but not loaded.
- `.bash_profile` and `.config/bash/`: bash.
- `.config/fish/`, `.config/ghostty/`, `.config/starship.toml`: one tool each.
- `.vimrc`, `.vim/`: vim, with plugins listed in `.vim/bundles.vim`.
- `.gitconfig.settings`: shared git settings.
- `.local/bin/dotfiles-*`: helper scripts. Some change the system: `dotfiles-brew-init` installs packages and `dotfiles-gitconfig-init` edits the global git config, so don't run them to test a change.

## Checks

```bash
.github/scripts/check-syntax.sh   # needs bash, zsh, fish and Python 3.11+; also run by CI
```

In an installed copy, where the repository is `~/.dotfiles`, run `GIT_DIR=~/.dotfiles GIT_WORK_TREE=~ ~/.github/scripts/check-syntax.sh`.

It only parses files. Test behavior in a new shell.

Changes to `master` go through a pull request.
