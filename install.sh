#!/bin/bash
set -euo pipefail

DOTFILE_DIR="$HOME/.dotfile"
BACKUP_DIR="$HOME/.dotfile-backup"
REPO_URL="git@github.com:subho007/.dotfile.git"

# Files to symlink: target -> link_name (both relative to $HOME)
SYMLINKS=(
    ".dotfile/zshrc:.zshrc"
    ".dotfile/zshenv:.zshenv"
    ".dotfile/gitconfig:.gitconfig"
    ".dotfile/gitignore:.gitignore"
    ".dotfile/pythonrc:.pythonrc"
)

# --- Helpers ---

info()  { printf "\033[34m[info]\033[0m  %s\n" "$1"; }
ok()    { printf "\033[32m[ok]\033[0m    %s\n" "$1"; }
warn()  { printf "\033[33m[warn]\033[0m  %s\n" "$1"; }
fail()  { printf "\033[31m[fail]\033[0m  %s\n" "$1"; }

# --- Check mode ---

run_check() {
    local errors=0

    info "Running installation check..."
    echo

    # macOS
    if [[ "$(uname)" == "Darwin" ]]; then
        ok "macOS detected"
    else
        fail "Not running macOS"; ((errors++))
    fi

    # Homebrew
    if command -v brew &>/dev/null; then
        ok "Homebrew installed"
    else
        fail "Homebrew not installed"; ((errors++))
    fi

    # Repo
    if [[ -d "$DOTFILE_DIR/.git" ]]; then
        ok "Dotfile repo exists at $DOTFILE_DIR"
    else
        fail "Dotfile repo not found at $DOTFILE_DIR"; ((errors++))
    fi

    # Symlinks
    for entry in "${SYMLINKS[@]}"; do
        local target="${entry%%:*}"
        local link_name="${entry##*:}"
        local link_path="$HOME/$link_name"

        if [[ -L "$link_path" ]]; then
            local current_target
            current_target=$(readlink "$link_path")
            if [[ "$current_target" == "$target" ]]; then
                ok "$link_name -> $target"
            else
                fail "$link_name points to '$current_target' (expected '$target')"; ((errors++))
            fi
        elif [[ -e "$link_path" ]]; then
            fail "$link_name exists but is not a symlink"; ((errors++))
        else
            fail "$link_name does not exist"; ((errors++))
        fi
    done

    # localconf
    if [[ -f "$HOME/.localconf.zsh" ]]; then
        ok "~/.localconf.zsh exists"
    else
        fail "~/.localconf.zsh missing (zshrc will error on source)"; ((errors++))
    fi

    # Brew bundle (check only reports missing, not outdated)
    if command -v brew &>/dev/null; then
        local missing
        missing=$(HOMEBREW_BUNDLE_FILE="$DOTFILE_DIR/Brewfile" brew bundle check 2>&1 | grep -c "needs to be installed" || true)
        if [[ "$missing" -eq 0 ]]; then
            ok "All Brewfile packages satisfied"
        else
            warn "$missing Brewfile entries need install/update (run 'brew bundle install')"
        fi
    fi

    echo
    if [[ $errors -eq 0 ]]; then
        ok "All checks passed"
        return 0
    else
        fail "$errors check(s) failed"
        return 1
    fi
}

# --- Install mode ---

run_install() {
    info "Starting dotfile installation..."
    echo

    # 1. macOS check
    if [[ "$(uname)" != "Darwin" ]]; then
        fail "This script only supports macOS"
        exit 1
    fi

    # 2. Install Homebrew
    if command -v brew &>/dev/null; then
        ok "Homebrew already installed"
    else
        info "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        # Load brew into current shell
        if [[ -f "/opt/homebrew/bin/brew" ]]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
        elif [[ -f "/usr/local/bin/brew" ]]; then
            eval "$(/usr/local/bin/brew shellenv)"
        fi
        ok "Homebrew installed"
    fi

    # 3. Clone repo if needed
    if [[ -d "$DOTFILE_DIR/.git" ]]; then
        ok "Dotfile repo already exists at $DOTFILE_DIR"
    else
        info "Cloning dotfile repo to $DOTFILE_DIR..."
        git clone "$REPO_URL" "$DOTFILE_DIR"
        ok "Repo cloned"
    fi

    # 4. Create symlinks
    cd "$HOME"
    for entry in "${SYMLINKS[@]}"; do
        local target="${entry%%:*}"
        local link_name="${entry##*:}"

        # Skip if already correctly linked
        if [[ -L "$link_name" ]]; then
            local current_target
            current_target=$(readlink "$link_name")
            if [[ "$current_target" == "$target" ]]; then
                ok "$link_name already linked"
                continue
            fi
        fi

        # Back up existing file (not symlink)
        if [[ -e "$link_name" && ! -L "$link_name" ]]; then
            mkdir -p "$BACKUP_DIR"
            mv "$link_name" "$BACKUP_DIR/$link_name"
            warn "Backed up existing $link_name to $BACKUP_DIR/"
        fi

        # Remove stale symlink if any
        [[ -L "$link_name" ]] && rm "$link_name"

        ln -s "$target" "$link_name"
        ok "Linked $link_name -> $target"
    done

    # 5. Create ~/.localconf.zsh if missing
    if [[ -f "$HOME/.localconf.zsh" ]]; then
        ok "~/.localconf.zsh already exists"
    else
        touch "$HOME/.localconf.zsh"
        ok "Created empty ~/.localconf.zsh"
    fi

    # 6. Brew bundle
    info "Installing Brewfile packages (this may take a while)..."
    HOMEBREW_BUNDLE_FILE="$DOTFILE_DIR/Brewfile" brew bundle install || warn "Some Brewfile items failed to install"
    ok "Brew bundle complete"

    echo
    ok "Installation complete!"
    info "Restart your shell or run: exec zsh"
    info "Zinit will auto-install plugins on first launch."
}

# --- Main ---

case "${1:-}" in
    --check|-c)
        run_check
        ;;
    --help|-h)
        echo "Usage: $(basename "$0") [--check|--help]"
        echo
        echo "  (no args)   Install dotfiles"
        echo "  --check     Verify installation"
        echo "  --help      Show this help"
        ;;
    "")
        run_install
        ;;
    *)
        fail "Unknown option: $1"
        echo "Run '$(basename "$0") --help' for usage"
        exit 1
        ;;
esac
