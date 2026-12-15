#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../upstream/palemoon"
export MOZCONFIG="$PWD/.mozconfig-xp"
export NAVIGATOR_XP_THUNKS="$PWD/../../build/xp-support/XPThunks.obj"
if [[ ! -s $NAVIGATOR_XP_THUNKS ]]; then
    bash ../../scripts/build-xp-thunks.sh
fi
export PATH="/usr/lib/llvm-21/bin:$PATH"
export LD="/usr/lib/llvm-21/bin/lld-link"
export WINDOWSSDKDIR="${WINDOWSSDKDIR:-/mnt/c/Program Files (x86)/Windows Kits/10}"
sdk=${XP_SDK_VERSION:-10.0.26100.0}
tools="$PWD/../../build/windows-x86/sdk-bin"
mkdir -p "$tools"
export XP_SDK_BIN="$WINDOWSSDKDIR/bin/$sdk/x64"
install -m755 ../../scripts/mt-wsl.sh "$tools/mt.exe"
export MT="$tools/mt.exe"
export XP_SDK_INC="$WINDOWSSDKDIR/Include/$sdk"
install -m755 ../../scripts/midl-wsl.sh "$tools/midl-wrapper"
ln -sfn midl-wrapper "$tools/midl"
ln -sfn /usr/lib/llvm-21/bin/llvm-lib "$tools/lib"
ln -sfn /usr/lib/llvm-21/bin/llvm-rc "$tools/rc.exe"
export PATH="$tools:$PATH"
vc="${XP_VC_DIR:-/mnt/c/Program Files (x86)/Microsoft Visual Studio/18/BuildTools/VC/Tools/MSVC/14.51.36231}"
export XP_CL="$vc/bin/Hostx64/x86/cl.exe"
export XP_ML="$vc/bin/Hostx64/x86/ml.exe"
export XP_DUMPBIN="$vc/bin/Hostx64/x86/dumpbin.exe"
install -m755 ../../scripts/dumpbin-wsl.sh "$tools/dumpbin"
install -m755 ../../scripts/ml-wsl.sh "$tools/ml-wrapper"
ln -sfn ml-wrapper "$tools/ml.exe"
# libffi's msvcc.sh invokes the assembler without the Windows suffix.
ln -sfn ml.exe "$tools/ml"
export AS=ml.exe
export LIB="$vc/lib/x86;$WINDOWSSDKDIR/Lib/$sdk/ucrt/x86;$WINDOWSSDKDIR/Lib/$sdk/um/x86"
export INCLUDE="$vc/../../../../DIA SDK/include;$vc/include;$WINDOWSSDKDIR/Include/$sdk/ucrt;$WINDOWSSDKDIR/Include/$sdk/shared;$WINDOWSSDKDIR/Include/$sdk/um;$WINDOWSSDKDIR/Include/$sdk/winrt"
export CC="clang-cl --target=i686-pc-windows-msvc -fuse-ld=lld"
export CXX="$CC -std:c++17"
if [[ ${1:-} == make ]]; then
    shift
    exec gmake -C ../../build/windows-x86 "$@"
fi
exec ./mach "${1:-configure}" "${@:2}"
