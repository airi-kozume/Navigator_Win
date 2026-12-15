# Rebuilding Kousaka Navigator 35.1.0 XP prerelease 1

Use Kousaka-Navigator-35.1.0-xp1-source.tar.xz attached to
https://github.com/airi-kozume/Navigator_Win/releases/tag/v35.1.0-xp1 .
GitHub's generated source downloads only contain the outer repository.
Extract under a short path in the WSL Linux filesystem with case sensitivity,
symlinks and executable bits intact. Allow at least 20 GiB of free space.
Run from the extracted Navigator-35.1.0-xp1 directory.

## Inputs

The browser and platform working trees already contain the Linux base edits,
all XP patches and generated resources. Do not run prepare-xp.sh on the
archive. That script is for maintainers with nested Git checkouts. The
archive needs no Git history. records/ contains both full commit IDs,
tracked binary diffs, extra file inventories, initial Linux deltas, and
the host tool versions. The original Linux archive SHA-256 was
720fd386c0adb371a15c38606e96240fd3791a12deac3ce2fc7740d90ebd894f.
The four restored files and the Windows manifest are present at their
build paths. The stored YY-Thunks source tar contains the full src tree and
MIT license from 34cef89dbe0609cc9e15f61c22f3e1981a6db279.
The build script extracts it and generates its header and link aliases.

Use WSL2 Ubuntu with Windows interop, Microsoft Visual Studio Build Tools
MSVC x86 14.51.36231, and Windows SDK 10.0.26100.0. The wrapper uses the
default Windows install paths. Set XP_VC_DIR, WINDOWSSDKDIR and XP_SDK_VERSION
if needed. The Microsoft development tools, SDK and runtime are external
prerequisites. See records/tools.txt for the Linux package versions.
Use Bash, GNU tar, Git, gcc/g++ 15, make, Python 3.14 with Pillow and pefile,
Perl, zip/unzip, xz, llvm/clang/lld 21, NASM, Yasm, NSIS and autoconf 2.69.
The generated configure scripts are included.

## Build from the full archive

    sha256sum --quiet -c SHA256SUMS
    cd apps/navigator
    bash scripts/configure-xp-wsl.sh
    bash scripts/configure-xp-wsl.sh make -j10
    bash scripts/configure-xp-wsl.sh make -C palemoon/installer stage-package
    bash packaging/package-xp.sh

Output is under build/release-xp1. Reduce the job count on smaller machines.
Use a fresh extraction for another build. Do not copy the raw object tree
to Windows. It contains symlinks, developer tools and SDK-derived files.

The released ZIP preserves the browser files tested in candidate 4.
Its test-only Microsoft runtime files were removed and notices, this
release's source link and a host download helper added. These are source
rebuild instructions. Build IDs, timestamps, object paths and incremental
compilation can change the resulting binary hashes. A byte-identical
rebuild is not claimed. Use the external SHA256SUMS for the published files.
See apps/navigator/RELEASE-XP1.md and XP-PORT.md for scope and limitations.

For local checks only, scripts/prepare-xp-runtime.sh requires curl and
cabextract. It verifies the Microsoft installer and extracts the private
test dependencies. For the Wine TLS harness use Wine 10 WoW64, Xvfb,
xdotool, OpenSSL, Python Pillow with XCB and the freshly built dist/bin/certutil.exe.

    bash scripts/prepare-xp-runtime.sh
    xvfb-run -a bash scripts/validate-xp-tls.sh build/release-xp1/*win32 build/xp-runtime

This creates isolated test profiles and a local certificate authority
under a temporary directory. Never publish the temporary directory.
