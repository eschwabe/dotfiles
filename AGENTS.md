# AGENTS.md

Guidance for coding agents working in this repository. Read `README.md` first for the layout and commands.

## Before changing files

- The repository is public. Keep names, tokens, work settings and machine-specific settings out of it. The git name and email live in `~/.config/git/config.local` on each device.
- `.claude/` holds the owner's personal Claude Code instructions and settings for all projects, not documentation of this repository.
- Private profiles import `homeModules.default` and `lib.mkHome`. Renaming those, or an option under `dotfiles`, breaks them.
- New files must be added to git before Nix can see them.

## Conventions

- Prefer Home Manager options to whole files, so that a private profile can add to them. Import plain TOML or JSON files into options where a module supports it.
- Give each new topic a module with a `dotfiles.<topic>.enable` option that defaults to `true`.
- Use `lib.mkDefault` only for values a private profile is likely to change. Other conflicts should fail the build.
- List a tool under Nix or Homebrew, not both. Homebrew is for Mac apps, fonts and tools that update often. The shared app list only holds apps the owner installs with Homebrew; other apps are managed by hand.
- Never add a Homebrew cleanup step. It would remove apps that something else installed.

## Checks

```bash
nix flake check
nix build --no-link .#homeConfigurations.linux.activationPackage
nix eval --raw .#homeConfigurations.macos.activationPackage.drvPath   # evaluates on Linux too
nix fmt -- $(git ls-files '*.nix')
.github/scripts/check-syntax.sh
```

Don't run `home-manager switch` to test a change, because it changes the owner's home directory.

Changes to `master` go through a pull request.
