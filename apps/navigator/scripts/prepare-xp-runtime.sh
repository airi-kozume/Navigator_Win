#!/bin/bash
# Extract only the app-local x86 development dependencies. Never run the installer.
set -euo pipefail
cd "$(dirname "$0")/../build"
hash=d305baa965c9cd1b44ebcd53635ee9ecc6d85b54210e2764c8836f4e9defa345
url="https://download.visualstudio.microsoft.com/download/pr/c168313d-1754-40d4-8928-18632c2e2a71/${hash^^}/VC_redist.x86.exe"
if [[ ! -f vc-x86.exe ]]; then
    curl -fsSL --proto '=https' --proto-redir '=https' -o vc-x86.exe "$url"
fi
printf '%s  vc-x86.exe\n' "$hash" | sha256sum -c -
mkdir -p redist-1427 xp-runtime
cabextract -q -F a10 -d redist-1427 vc-x86.exe
cabextract -q -d redist-1427/files redist-1427/a10
for path in redist-1427/files/{api_ms_*.dll,ucrtbase.dll,concrt140.dll,msvcp140.dll,vcruntime140.dll}; do
    name=${path##*/}
    if [[ $name == api_ms_* ]]; then name=${name//_/-}; fi
    install -m644 "$path" "xp-runtime/$name"
done
