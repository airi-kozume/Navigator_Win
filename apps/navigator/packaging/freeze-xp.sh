#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
app=apps/navigator
src=$app/upstream/palemoon
out=$(mktemp -d "$PWD/$app/build/freeze.XXXXXXXX")
root=$out/Navigator-35.1.0-xp1
echo "$out"
mkdir -p "$root/$app/vendor" "$root/records"
git diff --quiet HEAD || { echo "Commit the outer release inputs first" >&2; exit 1; }
git rev-parse HEAD > "$root/records/outer.commit"
git ls-files -z | tar --null -T - -cf - | tar -xf - -C "$root"
cp "$app"/build/port-input.*/source/patches/*.patch "$app"/build/port-input.*/extra-files.{tar,txt} "$root/records/"
for repo in "$src" "$src/platform"; do
    git -C "$repo" rev-parse HEAD > "$root/records/${repo##*/}.commit"
    git -C "$repo" diff --binary HEAD --ignore-submodules=all > "$root/records/${repo##*/}.diff"
    git -C "$repo" ls-files --others --exclude-standard > "$root/records/${repo##*/}.extra"
done
grep -Fxq 2ff220f69771d9b2c00262119473602387469b0b "$root/records/palemoon.commit"
grep -Fxq 719b9d6dcde5eb89416e98e59c66d107b44d11c6 "$root/records/platform.commit"
# Block accidental additions from ignored files or local test profiles.
{
    git -C "$src" ls-files --others --ignored --exclude-standard
    git -C "$src/platform" ls-files --others --ignored --exclude-standard | sed 's|^|platform/|'
} | grep -vE '(^|/)__pycache__/|\.pyc$' | LC_ALL=C sort > "$root/records/generated.txt"
diff -u <(printf '%s\n' .mozconfig-xp configure platform/configure platform/js/src/configure platform/js/src/old-configure platform/old-configure) "$root/records/generated.txt"
test ! -s "$root/records/platform.extra"
diff -u <(cat "$root/records/extra-files.txt"; echo palemoon/branding/unofficial/kousaka-navigator.VisualElementsManifest.xml) <(grep -v 'VisualElementsManifest' "$root/records/palemoon.extra"; grep 'VisualElementsManifest' "$root/records/palemoon.extra")
tar --exclude=.git --exclude=__pycache__ --exclude='*.pyc' -cf - "$src" | tar -C "$root" -xf -
while read -r file; do cmp "$src/$file" "$root/$src/$file"; done < "$root/records/extra-files.txt"
rev=34cef89dbe0609cc9e15f61c22f3e1981a6db279
git -C "$app/build/yy-thunks" archive "$rev" src LICENSE > "$root/$app/vendor/yy-thunks-$rev.tar"
dpkg-query -W clang-21 lld-21 llvm-21 yasm nasm nsis make python3 python3-pil python3-pefile autoconf2.69 > "$root/records/tools.txt"
(cd "$app/build/release-xp1"; sha256sum Kousaka-Navigator-35.1.0-xp1-win32.zip) > "$root/records/binary.sha256"
(cd "$app/build/release-xp1"; find *-win32 -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum) > "$root/records/payload.sha256"
cd "$root"
find . -type f ! -path ./SHA256SUMS -print0 | LC_ALL=C sort -z | xargs -0 sha256sum > SHA256SUMS
cd ..
archive=Kousaka-Navigator-35.1.0-xp1-source.tar.xz
tar -cf - Navigator-35.1.0-xp1 | xz -T4 -3 > "$archive"
mkdir verify
tar -C verify -xf "$archive"
cd verify/Navigator-35.1.0-xp1
sha256sum --quiet -c SHA256SUMS
diff -qr --no-dereference "$root" .
