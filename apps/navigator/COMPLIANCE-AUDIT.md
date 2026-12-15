# Kousaka Navigator prerelease compliance audit

Updated: 2026-12-08

## Product identity and attribution

The user has confirmed that the visible product name, icon, default Persona,
About artwork, and `KousakaNavigator` HTTP product token pass the WSLg branding
check. The desktop file, package name, launcher, executable basename, icon
installation path, and private library directory use Kousaka Navigator names.
The build now sets `MOZ_APP_BASENAME=KousakaNavigator` and
`MOZ_APP_VENDOR=Kousaka`, so new default profile/cache roots use Kousaka names.
The opaque upstream application GUID remains for extension compatibility; it
contains no Pale Moon mark and is not used as the product name. The packaged
`application.ini` values are `Name=Kousaka Navigator`,
`Vendor=Project Kousaka`, `UAName=KousakaNavigator`, and
`RemotingName=kousaka-navigator`. The executable also reports the Kousaka
identity at runtime.

About text and the package's build record identify Pale Moon and UXP as the
software basis. The source package preserves upstream copyright and license
files, `about:license`, and the source repositories' trademark notices. The
package recipe includes the complete LGPL-2.1 and CC BY-SA 3.0 texts for its
third-party artwork, plus GCC's GPL and runtime-exception texts.

The icon notice identifies Everaldo Coelho (YellowIcon), its Crystal Project
source on Wikimedia Commons, LGPL-2.1-or-later terms, and the orange recolor.
The bundled Persona notice identifies K-rey83, the exact AMO theme/version,
CC BY-SA 3.0, and the adapted frame image; the original XPI and full license
text are included.

The separate `about_box.jpg`/`about-background.png` artwork appears to depict
Ore no Imouto character art and has no separate license record. The project
owner explicitly authorized inclusion in this prerelease. That authorization
is recorded here; the image is not represented as CC BY-SA or otherwise
licensed for reuse, and it is not covered by the Persona add-on's license.

## Goanna name in the user agent

The UA identifies the engine as `Goanna`, factually and separately from the
`KousakaNavigator` product token. UXP's `platform/TRADEMARK` says Goanna's
owners claim common-law trademark protection, though it is not registered.
The package includes that upstream notice and uses no Goanna logo or
Goanna product branding. This is an engine attribution in the UA, not a claim
of affiliation. The full notice is retained in the frozen source bundle.

## Installed package and embedded resources

The kousaka4 package was extracted and inspected. Its desktop file, launcher,
package name, executable, and `/usr/lib/kousaka-navigator/` installation tree
use Kousaka names. The application resource archives are named
`kousaka-navigator.res`; they contain no `services/sync`, `weave/sync`, or
`about:palemoon` paths. The first-run bookmark resource contains Kousaka
project/release links; the user confirmed them in a fresh profile. A
connection-error page was also checked and names Kousaka Navigator.

The archive retains upstream internal preference filenames such as
`defaults/preferences/palemoon.js` and `palemoon-branding.js`, plus historical
Pale Moon add-on identifiers in the inherited blocklist. These are embedded
implementation data, not application names or visible controls. The About
dialog and license page identify Pale Moon and UXP factually as source
attribution; the package does not use them as product brands.

## Corresponding source

The frozen source recipe includes the exact Pale Moon base commit, pinned UXP
submodule tree, local tracked modifications and the separately copied
untracked theme frame, app configuration, Precise compatibility patch,
branding sources, package/build scripts, and build-infrastructure recipes.
Its manifest records the package SHA-256, target, compiler, and assembler.
The source bundle uses a buildable workspace layout and includes the exact
toolchain source inputs. Its manifest package hash matches the `.deb`, and its
adjacent SHA-256 sidecar verifies the source asset.

## Upstream services

The build has automatic Pale Moon updater checks disabled. It still contains
Pale Moon-hosted add-on discovery/update and blocklist endpoints in the
upstream code. Sync is disabled at configure time and excluded from the
installed browser. The branding script removes inherited Sync preferences
from generated defaults. The package contains no Sync client, interface, or
Sync endpoint configuration.

Pale Moon Sync's Terms of Service explicitly disallow accessing its service
from a third-party client unless specifically allowed in writing, and say
systematic use by other desktop clients needs prior express written permission.
Kousaka Navigator would be such a client if it used that service. The build
uses `--disable-sync`, which compiles Sync out and removes its preferences UI,
commands, resources, and service implementation from the product. Sync is not
a dormant or disabled Navigator feature. The pinned upstream source archive
necessarily retains the upstream source tree, while its included mozconfig
records that Sync is not built. The archived Sync ToS and
redistribution terms snapshots downloaded on 2026-12-08 are in `compliance/`,
with SHA-256 sidecars. This restriction concerns using the upstream service,
not the right to redistribute the MPL-covered source.

The remaining Pale Moon add-on and blocklist service endpoints are documented
upstream dependencies. The terms reviewed for this audit do not state the same
third-party-client prohibition for those endpoints. Their continued use is
identified as upstream service use; it should not be presented as a Kousaka
service or as evidence of project affiliation.

## Archived terms

The current [Pale Moon redistribution terms](https://www.palemoon.org/redist.shtml)
were saved verbatim as HTML on 2026-12-08; the page itself says it was last
updated 19 May 2026. The archived file's SHA-256 is recorded alongside it.
The Sync terms were also saved because they contain the direct restriction
above. The HTML snapshots are included for reproducible review, not as
substitutes for the live policy or legal advice.

## Release disposition

The project owner authorized the About artwork for this prerelease; a separate
reuse license is not asserted. Sync is compiled out and is not a Navigator
feature. The Debian maintainer is taken from the Navigator repository's public
commit metadata. Final package metadata, resource inspection, and the matching
source bundle are still being verified for this release candidate.

## Windows XP 35.1.0 prerelease 1, 2026-12-14

The earlier Linux results and permissions above remain specific to that
release. The project owner separately confirmed inclusion of the About
artwork in both XP prerelease archives. No broader reuse rights asserted.
The XP ZIP includes icon and theme notices and licenses, both trademark
notices, the platform license index, MPL 2.0 and the YY-Thunks MIT notice.
The corresponding source includes the original icon, theme XPI and both
About images, browser and platform trees, their third-party notices,
patches, generated inputs and archived YY-Thunks sources. See BUILD-XP.md.

The independent build omits Sync and the browser updater. Packaged brand
preferences disable application updates and clear the inherited update URL.
The About links retain factual attribution. Add-on discovery, add-on updates,
blocklist and captive portal URLs remain inherited. The project claims no
upstream endorsement or access to restricted services. No Microsoft runtime,
SDK DLL, installer or private profile is in the public browser ZIP. See
[Microsoft's redistribution guidance](https://learn.microsoft.com/en-us/cpp/windows/redistributing-visual-cpp-files/)
and the [2019 REDIST list](https://learn.microsoft.com/en-us/visualstudio/releases/2019/redistribution).
The host helper verifies Microsoft's installer hash and signature before
copying it for separate offline installation. The Linux source recipe and
existing service terms snapshots have not been replaced.
