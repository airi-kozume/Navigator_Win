#!/bin/bash
# Package an unpacked UXP stage or the verified private VM test directory.
set -euo pipefail
cd "$(dirname "$0")/.."
src=${1:-build/windows-x86/dist/kousaka-navigator}
out=${2:-build/release-xp1}
name=Kousaka-Navigator-35.1.0-xp1-win32
dest=$out/$name
mkdir -p "$out"
mkdir "$dest"
test -s "$src/xul.dll"
test -s "$src/browser/kousaka-navigator.res"
test ! -e "$out/$name.zip"
tar -C "$src" --dereference --exclude=./uninstall --exclude=./d3dcompiler_47.dll \
    --exclude='./api-ms-*.dll' --exclude='./*140.dll' --exclude=./ucrtbase.dll \
    --exclude=./Test.cmd --exclude=./YY-Thunks-LICENSE.txt -cf - . | tar -C "$dest" -xf -
mkdir "$dest/Notices"
cp compliance/YY-Thunks-LICENSE.txt branding/assets/COPYING.LGPL-2.1 branding/assets/ore-no-imouto/COPYING.CC-BY-SA-3.0 "$dest/Notices/"
cp branding/assets/NOTICE "$dest/Notices/Icon.txt"
cp branding/assets/ore-no-imouto/NOTICE "$dest/Notices/Theme.txt"
cp upstream/palemoon/platform/toolkit/content/license.html "$dest/Notices/"
cp upstream/palemoon/TRADEMARK "$dest/Notices/"
cp upstream/palemoon/platform/TRADEMARK "$dest/Notices/Goanna.txt"
cp packaging/Get-XP-Runtime.ps1 "$dest/"
cp RELEASE-XP1.md "$dest/README.txt"
printf '%s\r\n' '@echo off' 'cd /d "%~dp0" || exit /b 1' 'set "PROFILE=%TEMP%\KousakaXP-%RANDOM%-%RANDOM%"' 'mkdir "%PROFILE%" || exit /b 1' 'echo Testing with "%PROFILE%"' 'start "" /wait kousaka-navigator.exe -no-remote -profile "%PROFILE%" about:blank' > "$dest/Test.cmd"
(cd "$out"; zip -q -r "$name.zip" "$name"; unzip -tq "$name.zip")
