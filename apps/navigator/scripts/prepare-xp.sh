#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
src=upstream/palemoon
uxp=719b9d6dcde5eb89416e98e59c66d107b44d11c6
if [[ $(git -C "$src" rev-parse HEAD) != 2ff220f69771d9b2c00262119473602387469b0b ||
      $(git -C "$src/platform" rev-parse HEAD) != "$uxp" ||
      $(git -C "$src" rev-parse HEAD:platform) != "$uxp" ]]; then
    echo "Expected Navigator 35.1.0 upstream pins" >&2
    exit 1
fi
grep -Fxq MOZ_APP_BASENAME=KousakaNavigator "$src/palemoon/confvars.sh"
test -s "$src/palemoon/themes/linux/kousaka-theme-frame.jpg"
for file in "$PWD"/patches/windows-x86/*.patch; do
    if git -C "$src" apply --reverse --check "$file" 2>/dev/null; then
        continue
    fi
    git -C "$src" apply "$file"
done
brand="$src/palemoon/branding/unofficial"
cp "$brand/palemoon.VisualElementsManifest.xml" "$brand/kousaka-navigator.VisualElementsManifest.xml"
python3 - "$brand" <<'PY'
from pathlib import Path
from PIL import Image
import sys

brand = Path(sys.argv[1])
icons = Path('branding/assets/icons')
sizes = [16, 32, 48, 64]
frames = [Image.open(icons / f'{n}x{n}.png').convert('RGBA') for n in sizes]
for name in ['firefox', 'document', 'newtab', 'newwindow', 'pbmode']:
    frames[-1].save(brand / (name + '.ico'), bitmap_format='bmp',
                    sizes=[im.size for im in frames], append_images=frames[:-1])
for n in [70, 150]:
    Image.open(icons / '256x256.png').resize((n, n), Image.Resampling.LANCZOS).save(
        brand / f'VisualElements_{n}.png')
PY
cp config/mozconfig-xp "$src/.mozconfig-xp"
