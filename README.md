# Dotfiles

Personal configuration for macOS and Linux: zsh, bash, fish, Neovim, git, SSH, Ghostty, starship, VS Code, Claude Code, command-line tools and Mac apps. [Home Manager](https://nix-community.github.io/home-manager/) builds it with Nix.

## Set up a device

1. [Install Nix](https://nixos.org/download/). On a Mac, also [install Homebrew](https://brew.sh).
2. Clone the repository to `~/Repos/dotfiles`.
3. From that folder, switch to the configuration. Use `macos` for a Mac or `linux` for Linux:

   ```bash
   nix --extra-experimental-features 'nix-command flakes' run \
     github:nix-community/home-manager/release-26.11 -- switch -b backup --flake .#macos
   ```

Files already in the way are renamed to end in `.backup`. Check `~/.zprofile.backup` and `~/.zshenv.backup` for lines you still need.

Git configuration lives in `~/.config/git`. Put your git name and email in `~/.config/git/config.local`, along with settings that belong to one device, such as a credential helper. If there is a `~/.gitconfig`, move it away, because git lets it override these settings. Global ignore patterns go in `modules/git.nix`, not `~/.gitignore`.

### Sign commits with 1Password

`dotfiles.onePassword.enable` makes SSH and git signing use keys kept in the 1Password app. It is on for `macos`. To start signing commits:

1. In 1Password, turn on the SSH agent under Settings > Developer, and create an SSH key.
2. Add the public key to GitHub as a signing key. It only needs to be an authentication key too if you use SSH instead of HTTPS for repositories.
3. Tell git to use it on this device:

   ```bash
   git config --file ~/.config/git/config.local user.signingKey 'ssh-ed25519 AAAA...'
   git config --file ~/.config/git/config.local commit.gpgSign true
   ```

## Make a change

Edit the files here, then run `nix-home-switch`. To get changes merged on GitHub instead, run `nix-home-update`, which switches the checkout to `master` and pulls first. It keeps uncommitted edits, so they are applied too.

Both aliases work from any folder and expect the checkout in `~/Repos/dotfiles`. Only the configurations in `hosts/` set them, not private profiles. `nix-home-switch` is short for:

```bash
home-manager switch -b backup --flake ~/Repos/dotfiles#macos
```

On a Mac, this also installs missing apps from the Homebrew list, without upgrading or removing any, and resets the Mac, Rectangle and VS Code settings listed in `modules/` to the values there. Missing VS Code extensions are installed on any device that has VS Code. Other settings are left alone. Restart the Dock, Finder or Rectangle, or sign out, to apply changed Mac settings. Apps installed any other way, such as VS Code and Claude Code, are managed by hand. To undo a change, run `home-manager switch --rollback`. That doesn't restore earlier Mac or VS Code settings.

Dependabot opens a weekly pull request that updates the Nix packages. After merging it, run `nix-home-update`. Nix packages that only configurations older than 30 days use are deleted every week, so `--rollback` can't go back further than that.

To update the Nix packages by hand, run `nix flake update` and switch again. To get the newest Python and Rust, run `mise install python@latest rust@latest`. Until then, mise uses the newest versions already installed.

## Terminal shortcuts

- `z name` jumps to a folder you have used before.
- Ctrl+T finds a file with a preview, Option+C changes folder and Ctrl+R searches history.
- Ctrl+Option+` opens a drop-down Ghostty terminal from any app while Ghostty is running. macOS asks for the Accessibility permission first.

## Neovim

`vim` and `vi` open Neovim. Nix installs its plugins and the language servers for Python, Rust, Nix and shell scripts. C and C++ work if the device has `clangd`, which comes with Apple's command line tools.

Press `,` and wait to see the shortcuts. The main ones are:

- `,f` finds a file, `,b` an open buffer and `,g` text in files.
- F2 browses files and F3 lists the symbols in the current file.
- `,tp` goes to a definition and `,tn` goes back. `K` shows documentation, `grn` renames and `gra` lists fixes.
- `,h`, `,j`, `,k` and `,l` move between windows. Escape clears search highlights.
- `gcc` comments a line.
- [D2](https://d2lang.com) diagrams are formatted when you save. To preview one in the browser while you edit, run `d2 --watch diagram.d2` in a terminal.

Settings are in `config/nvim/init.lua`, and take effect after `nix-home-switch`.

## Layout

- `modules/`: shared settings, one file per topic. Each topic can be turned off, for example with `dotfiles.securityTools.enable = false`.
- `hosts/`: settings for one device.
- `config/`: files kept in their own format.
- `.claude/`: Claude Code settings and personal instructions. Each switch resets the settings listed there, including the permission lists, what auto mode trusts and, on a Mac, which commands skip the sandbox, and keeps any others on the device. Copy changes you want to keep into the repository first. Claude Code only starts if its sandbox works. On Ubuntu, [AppArmor can block it](https://code.claude.com/docs/en/sandbox-troubleshooting#apparmor-restriction-stops-bubblewrap), and the profile has to cover the `bwrap` that Nix installs in `/nix/store`.
- `templates/private-profile/`: starting point for a private profile.

Machine-specific shell settings can go in `~/.profile.d/*.sh` for zsh and bash, or `~/.config/fish/config.local.fish` for fish.

## AI tools

Each tool gets [my skills](https://github.com/eschwabe/skills), and code mode where the tool has it. Each switch adds these settings to the tool's own settings file.

| Tool | Install | Updates | Code mode | Skills update |
|---|---|---|---|---|
| Claude Code | By hand | On its own | Turned on here (experimental) | On their own |
| OpenCode 2 | Homebrew on a Mac, by hand on Linux | On its own | On by default | On their own |
| Pi | By hand | `pi update` | Turned on here | `pi update --extensions` |
| Antigravity | By hand | On its own | Not available | `agy plugin install https://github.com/eschwabe/skills` |

Nix installs none of them, because it would hold them at the version in `flake.lock`. Homebrew turns off the updates in Pi and Antigravity. Install the ones marked "by hand" with their own installers, then switch again to add the skills to Antigravity:

```bash
curl -fsSL https://pi.dev/install.sh | sh
curl -fsSL https://antigravity.google/cli/install.sh | bash
curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path   # Linux only
```

Claude Code asks once before it turns code mode on, and uses it only in terminal sessions. In auto mode, the safety check then reviews each script as a whole, not each tool call. Those sessions can't use Remote Control or Claude in Chrome, and can be resumed only with code mode on. To start one without it, run `claude --settings '{"env":{"CLAUDE_CODE_EXPERIMENTAL_CODE_MODE":"0"}}'`. [Anthropic's guide](https://code.claude.com/docs/en/code-mode) lists the other limits.

## Private profiles

A device that needs private settings has its own repository, which imports this one and adds settings, config files, packages and apps. Create it with:

```bash
nix flake init -t github:eschwabe/dotfiles#private-profile
```

Only one Home Manager configuration can be active for a user account, so switch to the private one on that device and not to this one as well.

- Lists such as packages, apps and aliases are combined.
- Setting an option to a different value than this repository fails the build. Use `lib.mkForce` to override it on purpose.
- A private profile can add its own files, but replacing a file managed here fails the build.
- Don't put secrets in either repository. Nix copies files to a folder that every user on the machine can read.

## Move from the old checkout

Earlier versions were a bare repository in `~/.dotfiles`, checked out over the home directory. Set up the device as above. Then check the folders below for files of your own, and `~/.dotfiles` for uncommitted or unpushed work, because this deletes them:

```bash
rm -rf ~/.dotfiles ~/.config/zsh ~/.config/zsh-disabled ~/.config/zsh-themes ~/.config/bash
rm -f ~/.gitconfig.settings ~/.gitconfig.example ~/.local/bin/dotfiles-{brew,gitconfig}-init ~/.config/fish/functions/dotfiles.fish
```

## Checks

Pull requests build the macOS and Linux configurations and test that conflicts with a private profile fail. To run the same checks locally:

```bash
nix flake check
.github/scripts/check-syntax.sh   # needs bash and Python 3.11+
```

## License

[MIT](LICENSE). Third-party files keep their own licenses.
