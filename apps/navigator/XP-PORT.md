# Navigator XP development build

The initial target is XP Professional SP3 x86 with SSE2. See the dated
checkpoints below and ../../BUILD-XP.md for the XP prerelease.

Start with the restored 35.1.0 Kousaka tree described in build/XP-HANDOFF.md,
including all four extra files. The scripts operate directly on this XP checkout.
Keep objects in build/windows-x86. From the repository root run

```sh
bash apps/navigator/scripts/prepare-xp.sh
bash apps/navigator/scripts/configure-xp-wsl.sh
```

The WSL recipe uses Bash, Git, Python 3 with Pillow, clang-cl and LLD 21,
NASM, Yasm, native NSIS, Windows SDK 10.0.26100.0 and VS Build Tools
14.51.36231. WSL interop must work for mt.exe. Start with a fresh object
directory when changing toolchains. See the script for local SDK overrides.
These development tools do not establish XP runtime compatibility.

The numbered patches are local changes against Pale Moon
2ff220f69771d9b2c00262119473602387469b0b and UXP
719b9d6dcde5eb89416e98e59c66d107b44d11c6. Retain each file's original
license and notices, including the Chromium BSD notices in IPC and MPL 2.0
in UXP. No external fork patches were imported. The original Precise NSS
change is under __USE_GNU. It provides no Windows compatibility.

The SDK check remains at 603 for declarations. The x86 linker subsystem is
5.01. Inspect actual EXEs and DLLs for versions, mitigation flags and all
imports including delayed and transitive CRT dependencies before running.
The clock fallback needs a sample within every 32-bit tick period. Exercise
rollover and QPC failure, concurrent Cairo initialization, and IPC timeout,
signal and broadcast races. Critical sections allow recursive acquisition.
Review SpiderMonkey and mozjemalloc SRW calls before attempting XP startup.

The Windows chrome uses the existing Kirino and Ayase frame. The ICO files
reuse the orange Crystal artwork under branding/assets/NOTICE. All five
icon roles currently use the same image. Audit shortcuts, installer art,
registry, services, profile paths, packaged resources and About rights before
distribution. Preserve generated icons, visual elements, both nested diffs
and extra files in a future source freeze. Linux validation does not cover XP.

## Build record, 2026-12-13

After configure, use `bash apps/navigator/scripts/configure-xp-wsl.sh build -j4`.
The same script accepts `make -j4 compile` after export for incremental work.
Use a fresh object directory before validation. Header and unified source
dependencies can be stale because this Linux host lacks action_cl.exe.
The MIDL wrapper uses WSL interop with the Windows compiler and SDK include
paths. The manifest wrapper temporarily stages local outputs in Windows
TEMP because mt.exe incorrectly prefixes UNC paths. No SDK files are shipped.

Configure succeeded. The generated make configuration selects i686, SSE2 for
optimization and the installer, 5.01 for the GUI and DLL subsystem, and the
Kousaka vendor, basename and UA. Staged application.ini has all four expected
identity values. The installer and packaged chrome remain unexamined.

Static inspection found PE32 i386 subsystem 5.01 in mozglue.dll, IA2Marshal.dll
and plugin-hang-ui.exe. Rebuilding mfbt and relinking mozglue after the
double-conversion constexpr change removed the remaining direct SRW and
condition variable imports. The allocator uses interlocked locks with a
Sleep fallback. Check contention, starvation and low-memory behavior on XP.
MSVCP140, VCRUNTIME140 and Universal CRT API sets remain dependencies.
An XP-compatible private runtime and transitive import audit are outstanding.

Clang 21 treats MIDL proxy function pointer mismatches as errors. The two
generated proxy directories retain warnings pending an x86 ABI review.
Verify manifest resources, SafeSEH and other mitigations on the final PEs.
The configure probe warnings about unused linker flags require separate
review. No browser startup, TLS, UI, profile, SSE2 execution, installer or
hardware tests have run. No release is authorized.

## XP x86 development checkpoint, 2026-12-14

The WSL build now emits a PE32 5.01 Kousaka launcher. That alone cannot
start the browser. The engine link, complete payload and XP tests remain
release gates. Keep the existing Linux branding changes in both source trees.

Run bash scripts/prepare-xp.sh from apps/navigator before configuring.
The WSL wrapper builds a private XP compatibility object from Chuyu-Team
YY-Thunks commit 34cef89dbe0609cc9e15f61c22f3e1981a6db279
(https://github.com/Chuyu-Team/YY-Thunks, MIT, see compliance/YY-Thunks-LICENSE.txt).
scripts/build-xp-thunks.sh adapts src/Build.cmd and the unit test project
header list to WSL, uses MSVC x86 SSE2 with stack checks, and supplies linker
aliases for optional hooks. Patch 31 selects the DLL startup entry point.
Retain the MIT notice with any copy. Test TLS initialization, synchronization
and startup on XP before relying on these fallbacks.

Run bash scripts/prepare-xp-runtime.sh with curl and cabextract for private
testing only. It pins the Microsoft x86 14.27.29114.0 package by SHA-256.
Windows Authenticode reported a valid Microsoft signature on the installer
checked here. It was extracted without installation. Confirm redistribution
rights and compatibility with the newer compiler before packaging.
Run python3 scripts/xp-imports.py build/windows-x86/dist/bin build/xp-runtime
with pefile, adding --system32 pointing to a reference XP SP3 x86 System32
for OS export checks. Review delayed imports separately. Microsoft runtime
DLLs report subsystem versions above 5.01. Preserve their original bytes
and verify actual loader behavior in the VM.

### Private VM candidate, same day

Full make and stage-package passed after connecting Microsoft dumpbin for
the module ordering check, copying NSIS inputs and selecting host Brotli.
From apps/navigator after configure and runtime preparation run

    bash scripts/configure-xp-wsl.sh make -j10
    bash scripts/configure-xp-wsl.sh make -C palemoon/installer stage-package
    bash scripts/stage-xp-test.sh

The last command writes a fresh test folder. Copy it locally to XP SP3
x86 and run Test.cmd. Decline the default browser prompt. Temporary
profiles remain under TEMP for diagnostics. No installer or uninstaller
is included. The private folder excludes d3dcompiler_47.dll because of
InitializeCriticalSectionEx. Check software graphics and WebGL separately.
Include concrt140.dll for MSVCP140 delayed imports.

Local Navigator-XP.zwD4wa8Q.zip SHA-256
f199d8e2c5750fcff63901277d260ce5d7b3b6c90973ae731a98a95876ba9bc1
passed unzip -t. Browser PEs report i386 5.01. Private export checks
found no missing symbols. XP system exports remain unchecked.
Packaged application.ini matched the required identity. Both resource
indexes were readable, including the Kousaka theme frame and About files.
No services/sync or weave/ paths appeared in those indexes.

Wine 10 WoW64 under Xvfb opened a fresh profile and displayed Kousaka
Navigator and the default browser prompt. With Wine's per-app winxp
version setting and default-browser prompt suppressed in a separate
test profile, a local JavaScript page displayed Windows NT 5.1, WOW64
and KousakaNavigator/35.1.0 in its title. Wine reported H.264 decoder
unavailable. This does not verify XP loader support, SSE2-only hardware,
TLS, media, complete identity, Sync absence or installer behavior.
No publication, source freeze or redistribution clearance.

### XP launch investigation, manifest revision 2

The user reported an application configuration error on XP with the first
candidate, including after installing the redistributable. Edition and
service pack remain unconfirmed. Suspect the launcher's asm.v1 application
element wrapping activeCodePage. Patch 04 removes that block, sets both
assembly architectures to x86 and adds the resource dependency. Regenerate
the object Makefile or rebuild module.res explicitly when upgrading.
Staging now checks the embedded resource with Python pefile.

Navigator-XP-manifest2.zip SHA-256
febb6f815143223e4eedee624686a7b61a45bf21785e883eaa573d53d7ebe0f9
has a flat archive root. Only the launcher bytes changed. ZIP integrity and
Wine winxp JavaScript title tests passed. XP retest pending. If the same
error persists collect the matching System log SideBySide events.

### Private VM candidate 3, process status imports

Manifest revision 2 reached the XP loader's K32GetProcessMemoryInfo
failure. Patch 35 sets PSAPI_VERSION=1 and links mozjs with psapi.lib.
Use a fresh object tree or rebuild js/src/Memory.obj, xpcom/base/
Unified_cpp_xpcom_base1.obj, widget/windows/WinMouseScrollHandler.obj
and dom/media/platforms/wmf/Unified_cpp_media_platforms_wmf0.obj before
relinking. Staging now rejects direct and delayed K32 imports.

Navigator-XP-psapi3.zip SHA-256
22a4d6e51833c4d7bd5d560d0c9bb7bab26f8d24942d3864b62510755ea66a9e
passed ZIP integrity and Wine winxp JavaScript title tests. Only mozjs.dll
and xul.dll changed. All six affected imports now reference psapi.dll.
XP retest and OS export verification remain pending.

### Private VM candidate 4, C++ synchronization

The XP report for candidate 3 identifies kernel32 5.1.2600.5512 (SP3)
and MSVCP140 14.27.29114.0 offset 0x17b53. Forcing the private Microsoft
runtime in Wine reproduced the same null read in the _Mtx_lock helper.
Earlier Wine runs did not establish compatibility with that runtime.

Patch 36 selects _DISABLE_CONSTEXPR_MUTEX_CONSTRUCTOR so the library
initializes synchronization storage. Recompile all objects in
config/external/icu/common, config/external/icu/i18n and media/libjxl
(451 here) or build fresh. Both icu78 and gkmedias now import
_Mtx_init_in_situ and _Cnd_init_in_situ. No runtime bytes changed.

Run bash scripts/smoke-xp-wine.sh with the staged directory, Wine 10,
Xvfb and xdotool. This keeps a fresh prefix and log beside the payload.
The native Microsoft MSVCP140 load and local JavaScript title passed.
The staged files matched the tested tree byte for byte. Only icu78.dll
and gkmedias.dll changed from candidate 3. ZIP integrity passed for
Navigator-XP-mutex4.zip SHA-256
1f4ff1baca6078a5bcfd669ca818783efe52ce2fe772aa3ffd71b82ea2b5fa85.

#### VirtualBox XP retest, 2026-12-14

The maintainer's screenshots confirm startup, the Kousaka Navigator
35.1.0 (32-bit) About dialog, orange icon, Kirino & Ayase toolbar theme
and rendering of the https://x.com/ landing page with a lock indicator.
The prior VM log identifies XP SP3. Edition remains unconfirmed.
The maintainer had installed the VC redistributable during troubleshooting.
Use candidate 4 as the VM startup baseline. The local ZIP hash was rechecked.

This is private prerelease evidence. Clean XP without the installed
redistributable, wrong-host and untrusted certificate rejection, media,
extensions, profile upgrades, SSE2-only execution and physical hardware
remain unverified. The screenshots show no sign-in test.
