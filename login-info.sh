# Short system summary printed when an interactive bash session starts:
# tmux sessions, memory, CPU and GPU. Sourced from the block that install.sh
# writes into ~/.bashrc. Remove that line there to turn the summary off.

printf '\n\033[1;36m===== System Information =====\033[0m\n\n'

if command -v tmux > /dev/null 2>&1; then
    __haku_tmux=$(tmux ls 2> /dev/null)
    if [ -n "$__haku_tmux" ]; then
        printf '\033[1;33m%s\033[0m\n' "$__haku_tmux"
    else
        printf '\033[1;33mNo active tmux sessions.\033[0m\n'
    fi
    unset __haku_tmux
else
    printf '\033[1;31mtmux is not installed.\033[0m\n'
fi

if command -v free > /dev/null 2>&1; then
    printf '\033[1;37mTotal Memory:\033[0m %s\n' "$(free -h | awk '/Mem:/ {print $2}')"
fi

if [ -r /proc/cpuinfo ]; then
    __haku_cpu=$(grep -m1 'model name' /proc/cpuinfo | sed 's/^.*: //')
    __haku_cores=$(lscpu 2> /dev/null | awk '/Core\(s\) per socket/ {c=$4} /Socket\(s\)/ {s=$2} END {print (c ? c : 1) * (s ? s : 1)}')
    printf '\033[1;37mCPU:\033[0m %s \033[0;32m(%sC/%sT)\033[0m\n' "$__haku_cpu" "${__haku_cores:-1}" "$(nproc)"
    unset __haku_cpu __haku_cores
fi

__haku_gpu=$(lspci 2> /dev/null | grep -i 'vga\|3d\|2d' | head -n 1 | sed 's/^.*: //')
printf '\033[1;37mGPU:\033[0m %s\n\n' "${__haku_gpu:-Not detected}"
unset __haku_gpu
