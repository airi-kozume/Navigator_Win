#!/bin/bash
set -euo pipefail
args=()
for arg in "$@"; do
    case "$arg" in
        /*) arg=$(wslpath -w "$arg") ;;
        -I/*) arg="-I$(wslpath -w "${arg#-I}")" ;;
    esac
    args+=("$arg")
done
(
export WSLENV="PATH/lp:INCLUDE/lp"
export INCLUDE="$XP_SDK_INC/um:$XP_SDK_INC/shared:$XP_SDK_INC/ucrt"
export PATH="${XP_CL%/*}:$XP_SDK_BIN:/mnt/c/Windows/System32"
exec "$XP_SDK_BIN/midl.exe" "${args[@]}"
)

# MIDL declares these private tables extern before defining them static.
# Clang retains external linkage, causing collisions across proxy units.
for source in "$@"; do
    [[ $source == *.idl ]] || continue
    proxy=$(basename "$source" .idl)_p.c
    if [[ -f $proxy ]]; then
        sed -i -E 's/^extern (const (MIDL_STUB_DESC Object_StubDesc|USER_MARSHAL_ROUTINE_QUADRUPLE UserMarshalRoutines))/static \1/' "$proxy"
    fi
done
