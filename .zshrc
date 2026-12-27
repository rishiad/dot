typeset -U path cdpath fpath manpath

HISTSIZE="10000"
SAVEHIST="10000"

HISTFILE="$HOME/.zsh_history"
mkdir -p "$(dirname "$HISTFILE")"

setopt HIST_FCNTL_LOCK
unsetopt APPEND_HISTORY
setopt HIST_IGNORE_DUPS
unsetopt HIST_IGNORE_ALL_DUPS
unsetopt HIST_SAVE_NO_DUPS
unsetopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_SPACE
unsetopt HIST_EXPIRE_DUPS_FIRST
setopt SHARE_HISTORY
unsetopt EXTENDED_HISTORY
setopt CORRECT


fpath=(${fpath:#/usr/local/share/zsh/site-functions})
fpath=("/opt/homebrew/share/zsh/site-functions" ${fpath:#/opt/homebrew/share/zsh/site-functions})

bindkey -v
bindkey '^A' beginning-of-line
bindkey '^E' end-of-line

export EDITOR='nvim'
export GPG_TTY="$(tty)"

alias ll='ls -la'

# Let Cargo use the active macOS toolchain instead of a stale Xcode path.
unset CARGO_TARGET_AARCH64_APPLE_DARWIN_LINKER

path_prepend() {
  local dir="$1"
  [[ -d "$dir" ]] || return 0
  [[ ":$PATH:" == *":$dir:"* ]] || PATH="$dir:$PATH"
}

path_prepend "$HOME/bin"
path_prepend "$HOME/go/bin"
path_prepend "$HOME/.local/bin"
path_prepend "/usr/bin"
path_prepend "/opt/homebrew/bin"
path_prepend "/usr/local/bin"


zsh_plugins=${ZDOTDIR:-$HOME}/.zsh_plugins
[[ -f ${zsh_plugins}.txt ]] || : >| ${zsh_plugins}.txt

antidote_root="/opt/homebrew/opt/antidote/share/antidote"
fpath=("$antidote_root/functions" $fpath)
autoload -Uz antidote
antidote_home="$(antidote home)"
if [[ ! -d "$antidote_home" || ! ${zsh_plugins}.zsh -nt ${zsh_plugins}.txt ]]; then
  antidote bundle <${zsh_plugins}.txt >|${zsh_plugins}.zsh
fi
[[ -f ${zsh_plugins}.zsh ]] && source ${zsh_plugins}.zsh

# Keep printable keys available while providing history search and suggestion acceptance.
bindkey -M viins '^[[A' history-substring-search-up
bindkey -M viins '^[OA' history-substring-search-up
bindkey -M viins '^[[B' history-substring-search-down
bindkey -M viins '^[OB' history-substring-search-down
bindkey -M viins '^P' history-substring-search-up
bindkey -M viins '^N' history-substring-search-down
bindkey -M viins '^Y' autosuggest-accept

autoload -Uz compinit
zcompdump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
mkdir -p "${zcompdump:h}"
compinit -C -d "$zcompdump"
if [[ -f "$zcompdump" && ( ! -f "$zcompdump.zwc" || "$zcompdump.zwc" -ot "$zcompdump" ) ]]; then
  zcompile "$zcompdump"
fi

if [[ $TERM != "dumb" ]] && (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

if (( $+commands[direnv] )); then
  eval "$(direnv hook zsh)"
fi

source "${${(%):-%x}:A:h}/.config/zsh/ctrl-g.zsh"
bindkey '^G' _ctrl_g

alias -- devs='cd ~/devs'
alias -- lg=gitui
alias -- zz=zellij
alias -- ll='ls -la'

# Pi Codex Voice native helper (macOS)
if [[ -d /opt/homebrew/opt/libiconv/lib ]]; then
  export RUSTFLAGS="${RUSTFLAGS:+$RUSTFLAGS }-L native=/opt/homebrew/opt/libiconv/lib"
fi
export HOMEBREW_NO_ENV_HINTS=1
export HOMEBREW_NO_ANALYTICS=1


# Added by Antigravity CLI installer
export PATH="/Users/rishiadhikari/.local/bin:$PATH"
