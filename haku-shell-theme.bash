# =================== haku-theme for bash ===================
# A two-line prompt:
#
#   user@host:~/path [UTC 19:25:11 | CST 13:25:11] -1042-
#   ■ "main(1a2b3c4d)" >
#
# The time is shown twice: in UTC and in a second zone, America/Chicago by
# default, labelled with that zone's current abbreviation (CST or CDT).
# To use another second zone, set HAKU_THEME_TZ before this file is sourced:
#   export HAKU_THEME_TZ=Asia/Shanghai
# The square turns into a red "error" after a command that failed.

: "${HAKU_THEME_TZ:=America/Chicago}"

# Current Git branch and the short hash of the current commit.
__haku_git_info() {
    local branch hash
    branch=$(git rev-parse --abbrev-ref HEAD 2> /dev/null) || return
    hash=$(git rev-parse --short=8 HEAD 2> /dev/null)
    printf '"%s%s" ' "$branch" "${hash:+($hash)}"
}

# Runs before every prompt, so the clocks and the status are always current.
__haku_prompt() {
    local exit_status=$?
    local reset='' user_host='' path='' time='' git='' arrow='' hist='' ok='' err=''
    case "$TERM" in
        dumb|'') ;;
        *)  reset='\[\033[00m\]'
            user_host='\[\033[01;32m\]'
            path='\[\033[01;36m\]'
            time='\[\033[01;35m\]'
            git='\[\033[01;33m\]'
            arrow='\[\033[01;92m\]'
            hist='\[\033[01;94m\]'
            ok='\[\033[01;32m\]'
            err='\[\033[01;31m\]' ;;
    esac
    local times status
    times="UTC $(TZ=UTC date +%T) | $(TZ=$HAKU_THEME_TZ date +'%Z %T')"
    if [ "$exit_status" -eq 0 ]; then
        status="${ok}■"
    else
        status="${err}error"
    fi
    PS1="${debian_chroot:+($debian_chroot)}${user_host}\u@\h${path}:\w ${time}[${times}] ${hist}-\!-${reset}\n${status} ${git}$(__haku_git_info)${arrow}> ${reset}"
}

# It must run first, or $? would be the status of another prompt command.
case ";${PROMPT_COMMAND:-};" in
    *";__haku_prompt;"*) ;;
    *) PROMPT_COMMAND="__haku_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
esac
# =================== haku-theme END ===================
