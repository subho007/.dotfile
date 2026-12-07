# OPENSPEC:START
# OpenSpec shell completions configuration
fpath=("/Users/subho/.zsh/completions" $fpath)
autoload -Uz compinit
compinit
# OPENSPEC:END

export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"
export LC_CTYPE="en_US.UTF-8"

starship_path=$(command -v starship)
source <("$starship_path" init zsh --print-full-init)

### Added by Zinit's installer
if [[ ! -f $HOME/.zinit/bin/zinit.zsh ]]; then
    print -P "%F{33}▓▒░ %F{220}Installing %F{33}DHARMA%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})…%f"
    command mkdir -p "$HOME/.zinit" && command chmod g-rwX "$HOME/.zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.zinit/bin" && \
        print -P "%F{33}▓▒░ %F{34}Installation successful.%f%b" || \
        print -P "%F{160}▓▒░ The clone has failed.%f%b"
fi

source "$HOME/.zinit/bin/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# Load a few important annexes, without Turbo
# (this is currently required for annexes)
zinit light-mode for \
    zdharma-continuum/z-a-rust \
    zdharma-continuum/z-a-as-monitor \
    zdharma-continuum/z-a-patch-dl \
    zdharma-continuum/z-a-bin-gem-node

### End of Zinit's installer chunk

zinit light mafredri/zsh-async

# History
zinit snippet OMZ::lib/history.zsh
zinit ice silent wait"0"
zinit snippet OMZ::plugins/history/history.plugin.zsh
zinit ice silent wait"0"
zinit light zdharma-continuum/history-search-multi-word
zinit light-mode wait lucid for OMZ::plugins/autojump/autojump.plugin.zsh

zinit ice silent wait:1 atload:_zsh_autosuggest_start
zinit light zsh-users/zsh-autosuggestions

zinit ice blockf; zinit light zsh-users/zsh-completions

zinit ice silent wait"0" atinit"zpcompinit; zpcdreplay"
zinit light zdharma-continuum/fast-syntax-highlighting
zinit light MichaelAquilina/zsh-you-should-use

####  zinit loaded plugin finished ####

## Zinit snippets
zinit is-snippet for OMZ::plugins/iterm2/iterm2.plugin.zsh
zinit is-snippet for OMZ::plugins/extract/extract.plugin.zsh

export AUTOSWITCH_DEFAULT_PYTHON="$(which python3)"
zinit load MichaelAquilina/zsh-autoswitch-virtualenv
zinit load Tarrasch/zsh-autoenv

# ZSH native config

# Menu based completion
zstyle ':completion:*' menu select

# Use mouse scroll as pager
export LESS=-FR

# iTerm shell integration
test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

# Load brew specific zsh conf
source "${HOME}/.dotfile/zsh-custom/brewconfpath.zsh"

# Load custom aliases
source "${HOME}/.dotfile/zsh-custom/alias.zsh"

# Load custom functions
source "${HOME}/.dotfile/zsh-custom/functions.zsh"

# Load local functions and custom configs with secrets
source "${HOME}/.localconf.zsh"

# Created by `pipx` on 2023-01-08 16:08:10
export PATH="$PATH:/Users/subho/.local/bin"

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

zinit light Aloxaf/fzf-tab

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/subho/.lmstudio/bin"

# Added by Windsurf
export PATH="/Users/subho/.codeium/windsurf/bin:$PATH"
eval "$(rbenv init -)"

# OpenClaw Completion
source "/Users/subho/.openclaw/completions/openclaw.zsh"

# rustup-managed toolchain (added by rustup setup)
. "$HOME/.cargo/env"

# GitHub token for Claude Code github MCP plugin (sourced from gh keyring)
export GITHUB_PERSONAL_ACCESS_TOKEN="$(gh auth token)"

# added by hubspot installer
export PATH="/Users/subho/.hubspot/bin:$PATH"

# Second Claude Code login (MatterSec account) "claude-matt", shares rules/skills/plugins with ~/.claude.
# Before each launch, links every project's memory/ so both logins read and write the same memory.
_claude_matt_link_memory() {
  local src=$HOME/.claude/projects dst=$HOME/.claude-matt/projects p m
  # current dir: make sure its memory exists in ~/.claude so it is shared from the very first session
  p=${PWD//[^a-zA-Z0-9]/-}
  mkdir -p "$src/$p/memory" "$dst/$p"
  # memory created inside claude-matt (real dir, nothing in ~/.claude yet): move it into ~/.claude
  for m in "$dst"/*/memory(N/); do
    [[ -L $m ]] && continue
    p=${${m:h}:t}
    [[ -e $src/$p/memory ]] && { print -u2 "claude-matt: $p has memory in both logins, left unlinked"; continue; }
    mkdir -p "$src/$p" && mv "$m" "$src/$p/memory"
  done
  # link every ~/.claude memory into claude-matt
  for m in "$src"/*/memory(N/); do
    p=${${m:h}:t}
    [[ -e $dst/$p/memory || -L $dst/$p/memory ]] && continue
    mkdir -p "$dst/$p" && ln -s "$m" "$dst/$p/memory"
  done
}
claude-matt() { _claude_matt_link_memory; CLAUDE_CONFIG_DIR=$HOME/.claude-matt command claude "$@"; }
