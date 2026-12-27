# Dotfiles

## Overview
Dotfile configurations for MacOS and Linux. The repository is set up to be installed in your $HOME directory. The dotfiles
include configuration for zsh, fish, vim, fonts, git, and other tools. The dotfiles are installed and managed with git.

## Installation
Dotfiles are installed using git commands. See this tutorial for details https://www.atlassian.com/git/tutorials/dotfiles.

```bash
git clone --bare https://github.com/eschwabe/dotfiles.git $HOME/.dotfiles

alias dotfiles='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'

dotfiles checkout

dotfiles config --local status.showUntrackedFiles no
```

## Customization
Bash sources any `~/.profile.d/*.sh` file at login, so machine-specific settings can go there. Zsh sources every file in `~/.config/zsh`.

Executable scripts may be added to `$HOME/.local/bin`.

## Direct pushes
A git hook stops pushes to the default branch of my own GitHub repositories, so that changes go through a pull request. It needs Git 2.54 or later (older versions ignore it) and runs alongside each repository's own hooks. `git push --no-verify` skips it.

## Checks
Pull requests run syntax checks on the shell files and validate the JSON and TOML settings.

## License
[MIT](LICENSE). Third-party files, such as the git completion script and the Vim color scheme, keep their own licenses.

## References
* https://github.com/andsens/homeshick
* https://github.com/robbyrussell/oh-my-zsh
* https://github.com/revans/bash-it
* https://github.com/mathiasbynens/dotfiles
* https://github.com/skwp/dotfiles
* https://github.com/r00k/dotfiles
* https://github.com/gf3/dotfiles?tab=readme-ov-file
