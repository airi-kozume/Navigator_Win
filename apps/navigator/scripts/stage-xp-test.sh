#!/bin/bash
# Private VM smoke test only. No installer or system-wide runtime.
set -euo pipefail
cd "$(dirname "$0")/../build"
dest=$(mktemp -d "$PWD/Navigator-XP.XXXXXXXX")
src=windows-x86/dist/kousaka-navigator
test -s "$src/xul.dll"
test -s "$src/browser/kousaka-navigator.res"
test -s xp-runtime/ucrtbase.dll
tar -C "$src" --dereference --exclude=./uninstall --exclude=./d3dcompiler_47.dll -cf - . | tar -C "$dest" -xf -
cp xp-runtime/*.dll "$dest/"
cp xp-support/LICENSE "$dest/YY-Thunks-LICENSE.txt"
cat > "$dest/Test.cmd" <<'CMD'
@echo off
cd /d "%~dp0"
set "PROFILE=%TEMP%\KousakaXP-%RANDOM%-%RANDOM%"
mkdir "%PROFILE%" || exit /b 1
echo Testing with "%PROFILE%"
start "" /wait kousaka-navigator.exe -no-remote -profile "%PROFILE%" about:blank
CMD
sed -i 's/$/\r/' "$dest/Test.cmd"
echo "$dest"
