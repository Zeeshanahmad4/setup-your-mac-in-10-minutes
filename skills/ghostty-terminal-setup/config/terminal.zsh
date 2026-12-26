# Switch Ghostty themes: type "theme" for the list, or "theme 2" to pick one
theme() {
  local cfg="$HOME/.config/ghostty/config" t
  case "$1" in
    0) t='light:Catppuccin Latte,dark:Catppuccin Mocha' ;;
    1) t='light:TokyoNight Day,dark:TokyoNight Storm' ;;
    2) t='light:Rose Pine Dawn,dark:Rose Pine' ;;
    3) t='light:Kanagawa Lotus,dark:Kanagawa Wave' ;;
    4) t='light:Gruvbox Light,dark:Gruvbox Dark' ;;
    5) t='light:Nord Light,dark:Nord' ;;
    *) print -l '0  Catppuccin' '1  TokyoNight' '2  Rose Pine' '3  Kanagawa' '4  Gruvbox' '5  Nord' '' 'Type: theme 1'; return ;;
  esac
  sed -i '' "s/^theme = .*/theme = $t/" "$cfg" && print "Saved: $t\nNow press Cmd + Shift + , to see it."
}

# History: remember more, share between tabs, skip duplicates.
# A command that starts with a space is not saved.
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

# Type a folder name to open it, without cd
setopt AUTO_CD

# Tab completion with a menu that ignores capital letters
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Up and Down search history for what you already typed
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# Prompt: folder, git branch, then an arrow (green = worked, red = failed)
autoload -Uz vcs_info add-zsh-hook
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats ' %F{magenta}%b%f'
zstyle ':vcs_info:git:*' actionformats ' %F{magenta}%b (%a)%f'
add-zsh-hook precmd vcs_info
setopt PROMPT_SUBST
PROMPT=$'\n''%F{blue}%B%3~%b%f${vcs_info_msg_0_}'$'\n''%(?.%F{green}.%F{red})❯%f '

# Colors for ls
export CLICOLOR=1
alias ll='ls -lah'

# Plugins (syntax highlighting must load last)
ZSH_PLUGINS="$HOME/.config/zsh/plugins"
[[ -r $ZSH_PLUGINS/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source $ZSH_PLUGINS/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -r $ZSH_PLUGINS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source $ZSH_PLUGINS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
