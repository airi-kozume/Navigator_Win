# Kousaka Navigator 35.1.0 for Windows XP • Experimental prerelease 1

For Windows XP SP3 x86 with SSE2. ZIP only, unsigned. Extract into a new
folder. Keep existing browsers and profiles separate. No automatic browser
updates. Do not use this experimental port for sensitive accounts.

## Prepare on a modern computer

Download the [Microsoft Visual C++ 14.27 x86 runtime](https://download.visualstudio.microsoft.com/download/pr/c168313d-1754-40d4-8928-18632c2e2a71/D305BAA965C9CD1B44EBCD53635EE9ECC6D85B54210E2764C8836F4E9DEFA345/VC_redist.x86.exe).
The ZIP includes an optional Get-XP-Runtime.ps1 for modern Windows
PowerShell. Run it from the extracted folder on the host to download and
verify the installer. It does not install anything. For manual downloads,
check the Microsoft signature and SHA-256
D305BAA965C9CD1B44EBCD53635EE9ECC6D85B54210E2764C8836F4E9DEFA345.

Copy the browser folder and VC_redist.x86.exe to XP. Install the runtime
there if needed. No connection to Microsoft from XP is required.
Run Test.cmd for a new temporary profile on each launch. The profile is
left in %TEMP% for diagnostics. Launch kousaka-navigator.exe directly for
normal profile selection. Decline default-browser registration.

## What was tested

The browser binaries from private candidate 4 opened in VirtualBox on XP
SP3, displayed About and the Kirino & Ayase theme, and rendered the X
landing page over HTTPS. That test had local runtime DLLs and an installed
redistributable. This public ZIP relies on the separate runtime. A clean
XP installation with that layout and physical SSE2-only systems remain
untested. Media, WebGL, extensions, profile upgrades and sustained use
need testing. The optional Direct3D compiler is omitted. Sync and the
browser updater are compiled out. Inherited add-on and blocklist endpoints
remain in the defaults. No service availability is guaranteed.

## Source and credits

Complete corresponding source for this build, including UXP and patches:
https://github.com/airi-kozume/Navigator_Win/releases/download/v35.1.0-xp1/Kousaka-Navigator-35.1.0-xp1-source.tar.xz

Use that asset for rebuilding. The automatic GitHub archives omit nested
source trees. See BUILD-XP.md in the full archive. Check SHA256SUMS on
the release page. Report XP issues at https://github.com/airi-kozume/Navigator_Win/issues
and visit https://github.com/Kousaka-Linux/Navigator for the project.

Project Kousaka independently builds Navigator from Pale Moon and UXP.
It is unaffiliated with Moonchild Productions and Mozilla. Their trademarks
belong to their respective owners. See about:license, license.txt and
Notices for licenses, attribution and trademark information. MPL-covered
source is available under MPL 2.0. YY-Thunks is by Chuyu-Team (MIT).
The orange icon adapts Everaldo Coelho's Crystal Project browser icon
(LGPL-2.1-or-later). The theme adapts K-rey83's Kirino & Ayase 2.0
(CC BY-SA 3.0). Separate About art is included by project owner authorization
for these Windows archives. No reuse license is granted for it here.
