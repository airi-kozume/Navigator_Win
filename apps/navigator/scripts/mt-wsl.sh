#!/bin/bash
set -euo pipefail
# mt prefixes WSL UNC paths incorrectly. Stage the linker output and its
# manifests on the Windows drive, copying back only on success.
if (( $# == 0 )); then
    exec "$XP_SDK_BIN/mt.exe"
fi
win_tmp=$(cd /mnt/c && /mnt/c/Windows/System32/cmd.exe /d /c 'echo %TEMP%' | tr -d '\r')
stage=$(mktemp -d "$(wslpath -u "$win_tmp")/navigator-mt-XXXXXXXX")
trap 'rm -f -- "$stage"/input*.manifest "$stage"/linked.*; rmdir "$stage"' EXIT
args=()
output=
for arg in "$@"; do
    case "$arg" in
        *.manifest)
            file="input${#args[@]}.manifest"
            cp -- "$arg" "$stage/$file"
            arg=$file ;;
        -OUTPUTRESOURCE:*)
            output=${arg#*:}
            output=${output%;*}
            file="linked.${output##*.}"
            cp -- "$output" "$stage/$file"
            arg="-OUTPUTRESOURCE:$file;${arg##*;}" ;;
    esac
    args+=("$arg")
done
(cd "$stage" && "$XP_SDK_BIN/mt.exe" "${args[@]}")
if [[ -n $output ]]; then
    cp -- "$stage/linked.${output##*.}" "$output"
fi
