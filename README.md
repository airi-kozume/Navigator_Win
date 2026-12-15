# 🌐 Kousaka Navigator

*Best experienced with an unreasonable affection for the old internet.*

**Welcome to the World Wide Web! Again.**

It's 2026. Netscape is dead, GTK2 is supposedly obsolete, and Ubuntu 12.04 hasn't received an official update in years.

Unfortunately, nobody asked Kirino.

Kousaka Navigator is an independently maintained browser based on Pale Moon and the Unified XUL Platform (UXP), bringing contemporary web browsing to classic Linux systems.

Yes, it runs on Ubuntu 12.04.

No, that isn't a typo.

And no, we aren't upgrading your entire operating system just to render a webpage.

## ☆ Why does this exist?

Remember when browsers had personality?

When toolbars were customizable, themes were more than three slightly different shades of grey, and installing a web browser didn't feel like installing another operating system?

We remember.

Kousaka Navigator exists because we like classic desktops, old computers, anime, and software that doesn't arbitrarily decide our hardware is too old.

Getting here involved compiler toolchains, dependency archaeology, several arguments with an assembler, and a particularly stubborn refusal to replace glibc.

Was this necessary?

Probably not.

Was it worth it?

Absolutely.

## ☆ Features

- Native GTK2 interface.
- Maintained Goanna browser engine.
- Classic XUL extension architecture.
- Lightweight Personas, featuring Kirino and Ayase by default.
- Authentic Crystal icon artwork, now with more orange!
- Contemporary HTTPS support through NSS.
- Ubuntu 12.04 and glibc 2.15 compatibility.
- Modern C++ runtime without replacing system libraries.
- SSE2 support, because your processor doesn't need AVX to deserve love.
- Native Debian packaging.
- No Electron. You're welcome.

### Bonus feature: Netscape compatibility, apparently?

Several contemporary browser identification services recognize Kousaka Navigator as Netscape Navigator.

One even identified it as **Netscape 35.1.0**.

We could change our User-Agent product name to prevent this.

We have elected not to.

Somewhere, a very confused browser detection library is keeping the spirit of Netscape alive.

## ☆ System requirements

| Platform | Status |
|---|---|
| Ubuntu 12.04 amd64 | Working in initial userspace testing |
| Ubuntu 12.04 i386 | Under development |
| Physical legacy hardware | Testing pending |
| An appreciation for Oreimo | Highly recommended |

You do not need a contemporary Linux distribution, a modern desktop environment, or a graphics card capable of rendering individual atoms.

The objective is to keep otherwise functional computers useful.

## ☆ Does the modern web work?

Our initial build has successfully visited:

- DuckDuckGo
- Bluesky
- YouTube
- GitHub
- Various browser identification and fingerprint testing websites

YouTube was somewhat sluggish during WSLg testing.

Then again, YouTube has a remarkable ability to make modern computers feel obsolete, too.

Website compatibility is not universal, and improvements remain ongoing.

## ☆ The technical stuff

For those who came for the engineering rather than the anime:

- Pale Moon / Unified XUL Platform
- GTK 2.24
- GCC 11.5 cross-toolchain
- Private libstdc++ and libgcc runtime
- glibc 2.15 target
- Yasm 1.3.0
- Isolated Precise build environments

The browser is built from maintained upstream source rather than an ancient browser release with a new coat of paint.

We modernize the application, not the entire operating system.

## ☆ Frequently asked questions

**Why GTK2?**

Because we like GTK2.

**Why Ubuntu 12.04?**

Because the pangolin deserves better.

**Why Kirino?**

Look at the name of the project.

**Is this Netscape?**

According to several websites, apparently.

**Is this an official Pale Moon release?**

No. Kousaka Navigator is independently maintained and independently branded.

**Is my fourteen-year-old operating system magically secure now?**

No. Navigator is a browser, not a miracle worker.

Upstream updates and security improvements are incorporated on a best-effort basis.

**Can I remove the anime theme?**

Technically, yes.

Kirino will remember this.

## ☆ Source code and releases

Every publicly distributed binary release will include a corresponding source bundle containing the relevant upstream source, pinned UXP revision, project modifications, and build configuration.

You shouldn't need to excavate ancient Git commits to discover what source code produced your browser.

Applicable licenses, copyright notices, and upstream attribution are preserved.

## ☆ Credits

Kousaka Navigator would not exist without the work of:

- [Pale Moon](https://www.palemoon.org/)
- [Unified XUL Platform](https://repo.palemoon.org/MoonchildProductions/UXP)
- GTK
- Mozilla NSS
- GNU Compiler Collection
- The countless developers who made the classic Linux desktop possible.

Kousaka Navigator is an independent project and is not affiliated with or endorsed by the Pale Moon project.

Please direct issues concerning our builds, packaging, and modifications to this repository.

### Artwork

Original Crystal icon artwork by Everaldo Coelho (YellowIcon), licensed under the LGPL, via Wikimedia Commons.

Modified to be more orange.

Because orange is important.

The bundled lightweight theme is adapted from a community-created Firefox theme licensed under CC BY-SA 3.0. Original creator attribution, source information, and applicable licensing are retained alongside the theme assets.

## ☆ Licensing

Kousaka Navigator incorporates code licensed under the Mozilla Public License 2.0 and other applicable open-source licenses.

Individual components, artwork, and theme assets retain their respective licenses. See the accompanying licensing documentation and corresponding source bundles for details.

---

**Made with free software, stubbornness, and entirely too much Oreimo.**

*It's not like we backported an entire browser for you or anything, baka!*

🧡 Happy browsing! 🧡

*This website is best viewed in Kousaka Navigator.*

## ☆ First amd64 prerelease

Kousaka Navigator 35.1.0 is available as an amd64 Ubuntu 12.04 prerelease.
It includes a matching frozen source bundle with the pinned UXP source. WSLg
and an SSE2-only QEMU launch check have passed; physical Precise hardware
validation is still pending. See the [release notes](apps/navigator/RELEASE-NOTES-35.1.0-pre1.md)
and [compliance audit](apps/navigator/COMPLIANCE-AUDIT.md).

## Windows XP, too

Kirino has made it to the Luna desktop. The experimental [Windows XP SP3
x86 build](https://github.com/airi-kozume/Navigator_Win/releases/tag/v35.1.0-xp1)
has its own [release notes](apps/navigator/RELEASE-XP1.md) and
[rebuild instructions](BUILD-XP.md). Grab the full source tarball attached
to the release if you want to build it yourself.
