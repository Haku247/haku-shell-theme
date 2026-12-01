# ===============================================================
#  .zshrc installed by haku-shell-theme (install.sh)
#  Edit freely; install.sh keeps a backup before it replaces this file.
# ===============================================================

# --- 1. Oh My Zsh ---
export ZSH="$HOME/.oh-my-zsh"

# The prompt comes from haku-shell-theme below, so no Oh My Zsh theme.
ZSH_THEME=""

plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
    extract
    sudo
)

[ -f "$ZSH/oh-my-zsh.sh" ] && source "$ZSH/oh-my-zsh.sh"

# --- 2. Prompt: haku-shell-theme (UTC and Chicago time) ---
# export HAKU_THEME_TZ=Asia/Shanghai    # uncomment to change the second clock
[ -f "$HOME/.config/haku-shell-theme/haku-shell-theme.zsh" ] && \
    source "$HOME/.config/haku-shell-theme/haku-shell-theme.zsh"

# --- 3. Aliases ---
alias ll='ls -lah'
alias ..='cd ..'
alias gs='git status'
alias cls='clear'
alias pve-unlock='sudo pct unlock'    # Proxmox: clear a locked container

# --- 4. Conda, when it is installed ---
if [ -f "$HOME/anaconda3/etc/profile.d/conda.sh" ]; then
    . "$HOME/anaconda3/etc/profile.d/conda.sh"
elif [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
    . "$HOME/miniconda3/etc/profile.d/conda.sh"
fi
for d in "$HOME/anaconda3/bin" "$HOME/miniconda3/bin"; do
    [ -d "$d" ] && export PATH="$d:$PATH"
done
unset d

# --- 5. Environment ---
export EDITOR='nano'
export LANG=en_US.UTF-8

# Tools installed under ~/.local/bin (uv, claude, codex, ...)
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# Machine-specific settings go in ~/.zshrc.local, which install.sh never touches.
# (Written as an if, so that a missing file does not leave a failed status
# behind and turn the first prompt red.)
if [ -f "$HOME/.zshrc.local" ]; then
    source "$HOME/.zshrc.local"
fi
