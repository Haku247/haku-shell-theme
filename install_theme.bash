#!/bin/bash
# Kept for older instructions: installs the shell prompt only.
# The full setup (shell and Emacs) is install.sh.
exec "$(dirname "$0")/install.sh" --no-emacs --no-packages "$@"
