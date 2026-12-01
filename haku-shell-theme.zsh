# =================== haku-theme for zsh ===================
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

setopt PROMPT_SUBST
: ${HAKU_THEME_TZ:=America/Chicago}

haku_git_info() {
    local branch hash
    branch=$(git rev-parse --abbrev-ref HEAD 2> /dev/null) || return
    hash=$(git rev-parse --short=8 HEAD 2> /dev/null)
    print -n "%F{yellow}\"${branch}${hash:+($hash)}\"%f "
}

haku_times() {
    print -n "UTC $(TZ=UTC date +%T) | $(TZ=$HAKU_THEME_TZ date +'%Z %T')"
}

haku_update_prompt() {
    local exit_status=$?
    local user_host="%F{green}%n@%m%f"
    local path_info="%F{cyan}%~%f"
    local time_info="%F{magenta}[$(haku_times)]%f"
    local history_info="%F{blue}-%h-%f"
    local status_icon
    if [[ $exit_status -eq 0 ]]; then
        status_icon="%F{green}■%f"
    else
        status_icon="%F{red}error%f"
    fi
    PROMPT="${user_host}:${path_info} ${time_info} ${history_info}
${status_icon} \$(haku_git_info)%F{92}> %f"
}

# Rebuilt before every prompt, so the clocks are always current.
autoload -Uz add-zsh-hook
add-zsh-hook precmd haku_update_prompt
# =================== haku-theme END ===================
