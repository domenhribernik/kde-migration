# Optimized .zshrc with purple and blue theme
# Created for brihy's Kitty terminal

# Enable Powerlevel10k instant prompt (must be at the top)
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Path to your oh-my-zsh installation
export ZSH="$HOME/.oh-my-zsh"

# Theme selection
ZSH_THEME="powerlevel10k/powerlevel10k"

# Set proper font mode for icons
POWERLEVEL9K_MODE='nerdfont-complete'

# Plugins (optimize order and load only what you need)
plugins=(
  git
  sudo
  docker
  pip
  python
  node
  npm
  colored-man-pages
  command-not-found
  history-substring-search
  zsh-syntax-highlighting  # Load syntax highlighting last for best compatibility
  zsh-autosuggestions      # Load after syntax highlighting
)

# Source oh-my-zsh
source $ZSH/oh-my-zsh.sh

# Set terminal color theme with Pywal (moved after oh-my-zsh to avoid conflicts)
(cat ~/.cache/wal/sequences &) 2>/dev/null

# Set TTY colors for console
source ~/.cache/wal/colors-tty.sh 2>/dev/null

# User configuration
export LANG=en_US.UTF-8
export EDITOR='nvim'  # Changed from vim to nvim based on your aliases

# Add ~/.local/bin to PATH
export PATH="$HOME/.local/bin:$PATH"

# Set terminal colors
export LS_COLORS="di=1;34:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43"

# Set ZSH key bindings
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# Custom aliases - grouped by category
# System operations
alias c="clear"
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias update="sudo apt update && pkcon update"
alias install="sudo apt install"
alias remove="sudo apt remove"
alias purge="sudo apt purge"

# File operations
alias ls="ls --color=auto"
alias ll="ls -la"
alias la="ls -a"
alias l="ls -CF"

# Application shortcuts
alias vim="nvim"
alias py="python3"
alias p10k="p10k configure"

alias tft="scrcpy -d -Sw -f --video-codec=h264 --max-size 1920 --video-bit-rate 12M --max-fps 60 --start-app=com.riotgames.league.teamfighttactics"

# Custom functions - more organized with comments
# Create a new directory and enter it
function mkcd() {
  mkdir -p "$@" && cd "$_";
}

# Extract most known archives with one command
function extract() {
  if [ -f $1 ] ; then
    case $1 in
      *.tar.bz2)   tar xjf $1     ;;
      *.tar.gz)    tar xzf $1     ;;
      *.bz2)       bunzip2 $1     ;;
      *.rar)       unrar e $1     ;;
      *.gz)        gunzip $1      ;;
      *.tar)       tar xf $1      ;;
      *.tbz2)      tar xjf $1     ;;
      *.tgz)       tar xzf $1     ;;
      *.zip)       unzip $1       ;;
      *.Z)         uncompress $1  ;;
      *.7z)        7z x $1        ;;
      *)           echo "'$1' cannot be extracted via extract()" ;;
    esac
  else
    echo "'$1' is not a valid file"
  fi
}

# Find a file with a pattern in name
function ff() { find . -type f -name "*$1*" -ls ; }

# Reload .zshrc
function reload() {
  source ~/.zshrc
  echo "ZSH config reloaded!"
}

# Set wallpaper and theme
function setwall() {
  mkdir -p ~/.wallpapers
  cp "$1" ~/.wallpapers/current.jpg
  wal -i ~/.wallpapers/current.jpg
  plasma-apply-wallpaperimage ~/.wallpapers/current.jpg
  echo "Theme and wallpaper set from: $1"
}

# Set terminal title
function precmd() {
  print -Pn "\e]0;%n@%m: %~\a"
}

# Load colorized completions
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}

# Install required components if missing
# Plugin/theme installation - moved to a separate function for better organization
function install_missing_components() {
  # Install Powerlevel10k if not present
  if [ ! -d ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k ]; then
    echo "Installing Powerlevel10k theme..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
  fi

  # Install required plugins if not present
  if [ ! -d ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting ]; then
    echo "Installing zsh-syntax-highlighting..."
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
  fi

  if [ ! -d ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions ]; then
    echo "Installing zsh-autosuggestions..."
    git clone https://github.com/zsh-users/zsh-autosuggestions.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
  fi
}

# Run the installation function
install_missing_components

# Add Powerlevel10k configuration
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh || {
  # If we don't have a p10k config yet, create a basic one for purple/blue theme
  p10k_config=~/.p10k.zsh
  if [ ! -f "$p10k_config" ]; then
    echo "# Creating initial p10k configuration with purple/blue theme..."
    cat > "$p10k_config" << 'EOF'
# p10k theme customization
typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_VIINS_FOREGROUND=blue
typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_VIINS_FOREGROUND=magenta
typeset -g POWERLEVEL9K_DIR_FOREGROUND=39
typeset -g POWERLEVEL9K_TIME_FOREGROUND=105
typeset -g POWERLEVEL9K_STATUS_OK_FOREGROUND=blue
typeset -g POWERLEVEL9K_STATUS_ERROR_FOREGROUND=magenta
# Font icons configuration
typeset -g POWERLEVEL9K_MODE=nerdfont-complete
EOF
    echo "P10k configuration created. Run 'p10k configure' for full customization."
  fi
}

# Run neofetch at startup (moved to end)
neofetch 2>/dev/null || echo "Neofetch not installed. Consider installing it with 'sudo apt install neofetch'"
