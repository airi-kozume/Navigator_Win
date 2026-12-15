#!/bin/bash
set -euo pipefail
args=()
for arg in "$@"; do
    if [[ $arg == /*.asm ]]; then
        arg=$(wslpath -w "$arg")
    fi
    args+=("$arg")
done
exec "$XP_ML" "${args[@]}"
