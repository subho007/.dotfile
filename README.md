# ZSH Dotfile

Personal macOS dotfiles for zsh, git, starship prompt, iTerm2, and Homebrew. Uses [zinit](https://github.com/zdharma-continuum/zinit) for fast, lazy-loaded zsh plugin management.

## Install

```bash
# Clone and run
git clone git@github.com:subho007/.dotfile.git ~/.dotfile
~/.dotfile/install.sh
```

Or if you've already cloned the repo:

```bash
cd ~/.dotfile
./install.sh
```

## What it does

1. Installs [Homebrew](https://brew.sh/) if missing
2. Clones the repo to `~/.dotfile` if not already there
3. Symlinks config files to `$HOME` (`zshrc`, `zshenv`, `gitconfig`, `gitignore`, `pythonrc`)
4. Creates an empty `~/.localconf.zsh` for machine-specific secrets/config
5. Installs all packages from the `Brewfile`

Zinit auto-installs its plugins on your first shell launch after install.

## Verify

```bash
./install.sh --check
```

Checks that all symlinks, dependencies, and configs are in place.

## Post-install

- **Restart your shell** (`exec zsh`) after installation
- **Local config**: Add machine-specific env vars and secrets to `~/.localconf.zsh` (not tracked by git)
- **Update packages**: Run `baseinstall` or `brew bundle --no-lock` with `HOMEBREW_BUNDLE_FILE` set

## License

MIT