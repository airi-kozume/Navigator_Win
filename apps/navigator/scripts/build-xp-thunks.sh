#!/bin/bash
# Adapted from Chuyu-Team's src/Build.cmd and Build_YY_Thunks_List_hpp.
# Keep stack checks and build directly from the pinned MIT source.
set -euo pipefail
cd "$(dirname "$0")/../build"
rev=34cef89dbe0609cc9e15f61c22f3e1981a6db279
mkdir -p xp-support
if [[ -f ../vendor/yy-thunks-$rev.tar ]]; then
    tar -xf "../vendor/yy-thunks-$rev.tar" -C xp-support
else
    if [[ ! -d yy-thunks ]]; then
        git init yy-thunks
        git -C yy-thunks fetch --depth 1 https://github.com/Chuyu-Team/YY-Thunks.git "$rev"
        git -C yy-thunks checkout --detach FETCH_HEAD
    fi
    [[ $(git -C yy-thunks rev-parse HEAD) == "$rev" ]]
    git -C yy-thunks diff --quiet HEAD
    git -C yy-thunks archive HEAD src LICENSE | tar -x -C xp-support
fi
cd xp-support
python3 - <<'PY'
import xml.etree.ElementTree as ET
from pathlib import Path
project = ET.parse('src/YY-Thunks.UnitTest/YY-Thunks.UnitTest.vcxproj')
headers = [e.get('Include','').replace(chr(92),'/') for e in project.iterfind('.//{*}ClInclude')]
includes = [h for h in headers if h.startswith('../Thunks/') and h.endswith('.hpp')]
assert includes
Path('src/Thunks/YY_Thunks_List.hpp').write_text(''.join(f'#include "{h}"\n' for h in includes))
# Build.cmd uses LibMaker's WeakExternFix for these optional 32-bit
# hooks. Use COFF fallback names instead. Keep the CRT's security cookie.
with Path('src/Thunks/YY_Thunks.cpp').open('ab') as out:
    for name in ('__acrt_atexit_table', '__pfnDllMainCRTStartupForYY_Thunks',
                 '__YY_Thunks_Disable_Rreload_Dlls', '__pfnYY_Thunks_CustomLoadLibrary'):
        out.write(f'\nextern "C" unsigned long xp_default{name} = 0;\n'.encode())
        out.write(f'#pragma comment(linker, "/alternatename:_{name}=_xp_default{name}")\n'.encode())
PY
vc="${XP_VC_DIR:-/mnt/c/Program Files (x86)/Microsoft Visual Studio/18/BuildTools/VC/Tools/MSVC/14.51.36231}"
inc="${WINDOWSSDKDIR:-/mnt/c/Program Files (x86)/Windows Kits/10}/Include/${XP_SDK_VERSION:-10.0.26100.0}"
export WSLENV="INCLUDE/lp"
export INCLUDE="$PWD/src/Thunks:$PWD/src/Shared:$PWD/src:$vc/include:$inc/ucrt:$inc/shared:$inc/um:$inc/winrt"
"$vc/bin/Hostx64/x86/cl.exe" /nologo /O1 /Os /Oi /GS /std:c++17 /utf-8 /Zc:sizedDealloc- /Zc:tlsGuards- /Zc:alignedNew- /arch:SSE2 /MD /Zl /c /DNDEBUG /DYY_Thunks_Target=__WindowsNT5_1 /FoXPThunks.obj 'src\Thunks\YY_Thunks.cpp'
