# Eza Aliases
alias ll="eza --hyperlink -l -h --icons --group-directories-first -b -F --git --sort=age"
alias lu="ll -a"
alias ly="eza --tree --icons --group-directories-first --sort=age"
compdef eza=ls

# Cat/Bat Aliases
if command -v bat >/dev/null 2>&1; then
  alias cat='bat'
fi

# Core Aliases
alias cls='clear'
alias grep='rg --color=auto'
alias diff='diff --color=auto'
alias df='df -h'

# Editor Alias
alias vi='nvim'

# Git Aliases
alias g='git'
alias ga='git add'
alias gcm='git commit -m'
alias gp='git push origin'
alias gcr='git clone'

# Homebrew Aliases (replacing pacman/yay)
alias install='brew install'
alias uninstall='brew uninstall'
alias update='brew update && brew upgrade'
alias installed='brew list'

# w3m Aliases
web-search() {
  w3m "https://lite.duckduckgo.com/lite/?q=${*// /+}"
}

# Extract Aliases
extract() {
  if [[ ! -f "$1" ]]; then
    echo "'$1' is not a valid file" >&2
    return 1
  fi
  case "$1" in
    *.tar.bz2|*.tbz2) tar xjf "$1" ;;
    *.tar.gz|*.tgz)   tar xzf "$1" ;;
    *.tar.xz|*.txz)   tar xJf "$1" ;;
    *.tar.zst|*.tzst) tar --zstd -xf "$1" ;;
    *.tar)            tar xf "$1" ;;
    *.bz2)            bunzip2 "$1" ;;
    *.gz)             gunzip "$1" ;;
    *.zip)            unzip "$1" ;;
    *.7z)             7z x "$1" ;;
    *.rar)            unrar x "$1" ;;
    *.xz)             unxz "$1" ;;
    *.zst)            unzstd "$1" ;;
    *)                echo "'$1' cannot be extracted via extract()" >&2; return 1 ;;
  esac
}
alias x=extract
