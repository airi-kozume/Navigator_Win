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
python3 - "$dest" <<'PY'
from pathlib import Path
import sys
import pefile

for path in Path(sys.argv[1]).rglob('*'):
    if path.suffix.lower() not in ('.dll', '.exe'):
        continue
    with pefile.PE(str(path), fast_load=True) as pe:
        pe.parse_data_directories(directories=[1, 13])
        if path.name.lower() in ('icu78.dll', 'gkmedias.dll'):
            imports = {i.name for dll in pe.DIRECTORY_ENTRY_IMPORT
                       if dll.dll.lower() == b'msvcp140.dll' for i in dll.imports}
            for lock, init in [(b'_Mtx_lock', b'_Mtx_init_in_situ'),
                               (b'_Cnd_wait', b'_Cnd_init_in_situ')]:
                if lock in imports and init not in imports:
                    sys.exit(f'{path.name} lacks {init.decode()} for the VC 14.27 runtime')
        for kind in ('IMPORT', 'DELAY_IMPORT'):
            for dll in getattr(pe, 'DIRECTORY_ENTRY_' + kind, []):
                for symbol in dll.imports:
                    if dll.dll.lower() == b'kernel32.dll' and (symbol.name or b'').startswith(b'K32'):
                        sys.exit(f'{path.name} imports {symbol.name.decode()}. Rebuild with PSAPI_VERSION=1.')
PY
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
