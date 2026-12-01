#!/usr/bin/env bash
# haku-shell-theme: one-step setup of a new machine.
#
# From a clone of the repository:
#     ./install.sh
# Straight from GitHub on a fresh server:
#     bash -c "$(curl -fsSL https://raw.githubusercontent.com/Haku247/haku-shell-theme/main/install.sh)"
#
# What it sets up:
#   packages  zsh, git, curl, Emacs and time zone data, when they are missing
#   zsh       Oh My Zsh, the two plugins the configuration uses, ~/.zshrc and the prompt
#   bash      the same prompt, added to ~/.bashrc between two marker lines
#   Emacs     ~/.emacs.d/init.el (file tree, tabbed terminals) and its packages
#
# Every file it replaces is first copied to <name>.bak-<date>-<time>.
# It is safe to run again; a second run updates what the first one installed.
#
# Options:
#   --no-packages   do not install system packages
#   --no-zsh        leave zsh alone
#   --no-bash       leave ~/.bashrc alone
#   --no-emacs      leave Emacs alone
#   --no-chsh       do not make zsh the login shell
#   -h, --help      show this text

set -euo pipefail

REPO_URL="https://github.com/Haku247/haku-shell-theme.git"
CONF="$HOME/.config/haku-shell-theme"
STAMP=$(date +%Y%m%d-%H%M%S)
DO_PACKAGES=1 DO_ZSH=1 DO_BASH=1 DO_EMACS=1 DO_CHSH=1
BACKUPS=()
NOTES=()

say()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
note() { printf '    %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; NOTES+=("$*"); }

for arg in "$@"; do
    case "$arg" in
        --no-packages) DO_PACKAGES=0 ;;
        --no-zsh)      DO_ZSH=0 ;;
        --no-bash)     DO_BASH=0 ;;
        --no-emacs)    DO_EMACS=0 ;;
        --no-chsh)     DO_CHSH=0 ;;
        -h|--help)     sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown option: $arg (try --help)" >&2; exit 2 ;;
    esac
done

have() { command -v "$1" > /dev/null 2>&1; }

# Copy SRC to DEST, keeping a dated copy of a DEST that would change.
put_file() {
    local src=$1 dest=$2
    mkdir -p "$(dirname "$dest")"
    if [ -e "$dest" ] && ! cmp -s "$src" "$dest"; then
        cp -p "$dest" "$dest.bak-$STAMP"
        BACKUPS+=("$dest.bak-$STAMP")
    fi
    cp "$src" "$dest"
}

# ---------------------------------------------------------------- packages --

install_packages() {
    local want=()
    have git  || want+=(git)
    have curl || want+=(curl)
    if [ "$DO_ZSH" = 1 ] && ! have zsh; then want+=(zsh); fi
    if [ "$DO_EMACS" = 1 ] && ! have emacs; then want+=(emacs); fi
    [ -e /usr/share/zoneinfo/America/Chicago ] || want+=(tzdata)
    if [ ${#want[@]} -eq 0 ]; then
        note "everything needed is already installed"
        return 0
    fi
    note "missing: ${want[*]}"

    local sudo=""
    if [ "$(id -u)" -ne 0 ]; then
        if have sudo && { sudo -n true 2> /dev/null || [ -t 0 ]; }; then
            sudo="sudo"          # asks for the password when it needs one
        elif ! have brew; then
            warn "cannot install ${want[*]}: no root access. Install them and run install.sh again."
            return 0
        fi
    fi

    if have apt-get; then
        $sudo env DEBIAN_FRONTEND=noninteractive apt-get update -qq
        $sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${want[@]/#emacs/emacs-nox}"
    elif have dnf; then
        $sudo dnf install -y -q "${want[@]/#emacs/emacs-nox}"
    elif have yum; then
        $sudo yum install -y -q "${want[@]/#emacs/emacs-nox}"
    elif have pacman; then
        $sudo pacman -S --noconfirm --needed "${want[@]/#emacs/emacs-nox}"
    elif have zypper; then
        $sudo zypper --non-interactive install "${want[@]/#emacs/emacs-nox}"
    elif have brew; then
        brew install "${want[@]/#tzdata/coreutils}"
    else
        warn "no known package manager found. Install ${want[*]} by hand and run install.sh again."
    fi
}

# -------------------------------------------------------------- the files --

# The directory this script lives in, or a fresh clone when it was piped in.
locate_source() {
    SRC=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2> /dev/null && pwd || true)
    if [ -n "$SRC" ] && [ -f "$SRC/haku-shell-theme.zsh" ]; then
        return 0
    fi
    have git || { echo "git is needed to fetch the repository" >&2; exit 1; }
    SRC="$HOME/.local/share/haku-shell-theme"
    if [ -d "$SRC/.git" ]; then
        git -C "$SRC" pull -q --ff-only || warn "could not update $SRC, using the copy that is there"
    else
        mkdir -p "$(dirname "$SRC")"
        git clone -q --depth 1 "$REPO_URL" "$SRC"
    fi
}

install_theme_files() {
    mkdir -p "$CONF"
    cp "$SRC/haku-shell-theme.zsh" "$SRC/haku-shell-theme.bash" "$SRC/login-info.sh" "$CONF/"
    note "theme files in $CONF"
}

# -------------------------------------------------------------------- zsh --

clone_once() {
    local url=$1 dest=$2
    if [ -d "$dest" ]; then
        return 0
    fi
    git clone -q --depth 1 "$url" "$dest" || warn "could not fetch $url"
}

setup_zsh() {
    if ! have zsh; then
        warn "zsh is not installed, so the zsh setup was skipped"
        return 0
    fi
    clone_once https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
    local plugins="$HOME/.oh-my-zsh/custom/plugins"
    clone_once https://github.com/zsh-users/zsh-autosuggestions.git "$plugins/zsh-autosuggestions"
    clone_once https://github.com/zsh-users/zsh-syntax-highlighting.git "$plugins/zsh-syntax-highlighting"
    put_file "$SRC/zshrc" "$HOME/.zshrc"
    note "~/.zshrc installed"
}

make_zsh_login_shell() {
    have zsh || return 0
    local zsh_path user current
    zsh_path=$(command -v zsh)
    user=$(id -un)
    current=$( { getent passwd "$user" 2> /dev/null || true; } | cut -d: -f7)
    current=${current:-${SHELL:-}}
    if [ "$current" = "$zsh_path" ]; then
        return 0
    fi
    if [ "$(id -u)" -eq 0 ]; then
        chsh -s "$zsh_path" "$user" && note "login shell is now zsh"
    elif have sudo && sudo -n true 2> /dev/null; then
        sudo chsh -s "$zsh_path" "$user" && note "login shell is now zsh"
    else
        NOTES+=("To make zsh your login shell, run: chsh -s $zsh_path")
    fi
}

# ------------------------------------------------------------------- bash --

setup_bash() {
    local rc="$HOME/.bashrc"
    local start="# >>> haku-shell-theme start >>>"
    local end="# <<< haku-shell-theme end <<<"
    touch "$rc"
    local tmp
    tmp=$(mktemp)
    # Drop a block left by an earlier run, then add the current one.
    awk -v s="$start" -v e="$end" '
        $0 == s { skip = 1; next }
        $0 == e { skip = 0; next }
        !skip   { print }' "$rc" > "$tmp"
    cat >> "$tmp" <<EOF
$start
# Only in interactive shells: output from here would break scp and rsync.
case \$- in
    *i*)
        [ -f "\$HOME/.config/haku-shell-theme/login-info.sh" ] && . "\$HOME/.config/haku-shell-theme/login-info.sh"
        [ -f "\$HOME/.config/haku-shell-theme/haku-shell-theme.bash" ] && . "\$HOME/.config/haku-shell-theme/haku-shell-theme.bash"
        ;;
esac
$end
EOF
    if ! cmp -s "$tmp" "$rc"; then
        cp -p "$rc" "$rc.bak-$STAMP"
        BACKUPS+=("$rc.bak-$STAMP")
        cat "$tmp" > "$rc"
    fi
    rm -f "$tmp"
    note "~/.bashrc has the prompt block"
}

# ------------------------------------------------------------------ Emacs --

setup_emacs() {
    if ! have emacs; then
        warn "Emacs is not installed, so the Emacs setup was skipped"
        return 0
    fi
    local version
    version=$(emacs --batch --eval '(princ emacs-major-version)' 2> /dev/null || echo 0)
    if [ "$version" -lt 27 ]; then
        warn "Emacs $version is too old for this configuration (27 or newer is needed)"
        return 0
    fi
    if [ -e "$HOME/.emacs" ]; then
        warn "~/.emacs exists and takes precedence over ~/.emacs.d/init.el. Move it away to use the new configuration."
    fi
    put_file "$SRC/emacs/init.el" "$HOME/.emacs.d/init.el"
    note "~/.emacs.d/init.el installed (Emacs $version)"
    note "fetching Emacs packages, this takes a minute the first time"
    local log
    log=$(mktemp)
    if emacs --batch -l "$HOME/.emacs.d/init.el" > "$log" 2>&1; then
        note "Emacs packages are in place"
    else
        warn "Emacs could not fetch all of its packages; it will try again when it starts. Log: $log"
        return 0
    fi
    rm -f "$log"
}

# ------------------------------------------------------------------- main --

if [ "$DO_PACKAGES" = 1 ]; then
    say "System packages"
    install_packages
fi

locate_source
say "Theme files"
install_theme_files

if [ "$DO_ZSH" = 1 ]; then
    say "zsh"
    setup_zsh
    if [ "$DO_CHSH" = 1 ]; then make_zsh_login_shell; fi
fi

if [ "$DO_BASH" = 1 ]; then
    say "bash"
    setup_bash
fi

if [ "$DO_EMACS" = 1 ]; then
    say "Emacs"
    setup_emacs
fi

say "Done"
if [ ${#BACKUPS[@]} -gt 0 ]; then
    note "files that were replaced have copies here:"
    for f in "${BACKUPS[@]}"; do note "  $f"; done
fi
if [ ${#NOTES[@]} -gt 0 ]; then
    note "to look at:"
    for n in "${NOTES[@]}"; do note "  $n"; done
fi
note "open a new terminal, or run 'exec zsh', to see the prompt"
note "in Emacs: F8 file tree, F9 terminal, F10 new terminal tab, M-1 to M-9 switch tabs"
