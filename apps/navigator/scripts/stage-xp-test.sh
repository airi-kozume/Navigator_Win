#!/bin/bash
# Private VM smoke test only. No installer or system-wide runtime.
set -euo pipefail
cd "$(dirname "$0")/../build"
dest=$(mktemp -d "$PWD/Navigator-XP.XXXXXXXX")
src=windows-x86/dist/kousaka-navigator
test -s "$src/xul.dll"
test -s "$src/browser/kousaka-navigator.res"
test -s xp-runtime/ucrtbase.dll
# Check the actual executable. An incremental link can reuse stale module.res.
python3 - "$src/kousaka-navigator.exe" <<'PY'
import sys
import xml.etree.ElementTree as ET
import pefile

with pefile.PE(sys.argv[1], fast_load=True) as pe:
    pe.parse_data_directories(directories=[2])
    manifest, = [entry for group in pe.DIRECTORY_ENTRY_RESOURCE.entries
                 if group.id == 24 for entry in group.directory.entries if entry.id == 1]
    for language in manifest.directory.entries:
        data = language.data.struct
        root = ET.fromstring(pe.get_data(data.OffsetToData, data.Size))
        ns = '{urn:schemas-microsoft-com:asm.v1}'
        ids = root.findall('.//' + ns + 'assemblyIdentity')
        if (root.find(ns + 'application') is not None or
                {i.get('name') for i in ids} !=
                {'Kousaka.KousakaNavigator', 'Microsoft.Windows.Common-Controls'} or
                any(i.get('processorArchitecture') != 'x86' for i in ids)):
            sys.exit('Unexpected XP launcher manifest. Rebuild palemoon/app/module.res.')
PY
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
