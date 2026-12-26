# -- XDG base directories
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

# -- Editor
export EDITOR="nvim"
export VISUAL="nvim"

# -- GPG
export GPG_TTY=$(tty)

# -- PATH
export PATH="$HOME/.local/bin:$PATH"

# -- Homebrew (Apple Silicon)
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# -- Pager
if command -v bat >/dev/null 2>&1; then
  export MANPAGER="bat -l man -p"
fi

# -- Starship
export STARSHIP_CONFIG="$ZDOTDIR/starship.toml"
