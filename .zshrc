# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="agnoster"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
    git
    sudo
    extract
    zsh-autosuggestions
    zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"


##################################################

# --- ALIAS ---
alias nano='nano -lmic'
alias sudo='sudo '
alias zshrc='$EDITOR $HOME/.zshrc'

# --- DISPLAY MANAGER ---
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
    exec Hyprland > /dev/null 2>&1
fi

# --- VARIABLES DE ENTORNO ---
export EDITOR='nvim'
export RANGER_LOAD_DEFAULT_RC=FALSE

# --- C/C++ Compile+Run (executable is saved in .RUN folder) ---
cpprun() {

        # VALIDACIONES
        if [ -z "$1" ]; then
                echo "Example: cpprun MAIN.cpp"
                return 1
        fi

        # VARIABLES  --> Alias
        filename="$1"
        basename="${filename%.cpp}"

        # COMAND
        clear
        mkdir -p ./.RUN
        g++ -std=c++23 "$filename" -Wall -Wextra -o ./.RUN/"$basename" && ./.RUN/"$basename"
}
crun() {

        # VALIDACIONES
        if [ -z "$1" ]; then
                echo "Example: crun MAIN.c"
                return 1
        fi

        # VARIABLES  --> Alias
        filename="$1"
        basename="${filename%.c}"
}

# --- WAYLE CAVA (start/stop audio capture, *widget always visible) ---
wayle() {
    if [[ "$1" == cava && "$2" == stop ]]; then
        command wayle config set modules.cava.high-cutoff 1 >/dev/null || return 1
        print -r -- "cava stopped (high-cutoff = $(command wayle config get modules.cava.high-cutoff))"
    elif [[ "$1" == cava && "$2" == start ]]; then
        command wayle config reset modules.cava.high-cutoff
    elif [[ "$1" == cava && ( "$2" == framerate || "$2" == fps ) ]]; then
        wayle-cava-framerate "${@:3}"
    else
        command wayle "$@"
    fi
}

# --- WAYLE CAVA (set visualizer framerate, integer 0..100) ---
wayle-cava-framerate() {
    if (( $# != 1 )) || [[ ! "$1" =~ ^[0-9]+$ ]] || (( ${#1} > 3 )); then
        print -u2 "Usage: wayle cava framerate <integer 0..100>"
        return 1
    fi
    local fps=$((10#$1))
    if (( fps < 0 || fps > 100 )); then
        print -u2 "framerate out of range: $fps (allowed 0..100)"
        return 1
    fi
    command wayle config set modules.cava.framerate "$fps" >/dev/null || return 1
    print -r -- "framerate set to $(command wayle config get modules.cava.framerate)"
}

