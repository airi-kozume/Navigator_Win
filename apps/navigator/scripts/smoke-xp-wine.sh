#!/bin/bash
# Private test only. Exercise the same MSVC runtime as the XP package.
set -euo pipefail
cd "${1:?pass the staged test directory}"
test -f msvcp140.dll
export WINEPREFIX=$(mktemp -d "$PWD/../wine-xp.XXXXXXXX")
export WINEDEBUG=fixme-all,+loaddll
export WINEDLLOVERRIDES='mscoree,mshtml=;msvcp140,concrt140,vcruntime140=n'
log=$WINEPREFIX/startup.log
echo "$log"
xvfb-run -a bash -eu <<'TEST' >"$log" 2>&1
wine reg add 'HKCU\Software\Wine\AppDefaults\kousaka-navigator.exe' /v Version /d winxp /f
mkdir "$WINEPREFIX/drive_c/test"
echo 'user_pref("browser.shell.checkDefaultBrowser", false);' > "$WINEPREFIX/drive_c/test/user.js"
wine kousaka-navigator.exe -no-remote -profile C:/test 'data:text/html,<script>document.title=navigator.userAgent</script>' &
for attempt in {1..45}; do
    sleep 1
    if xdotool search --onlyvisible --name 'Windows NT 5\.1.*KousakaNavigator/' getwindowname %@; then
        xdotool key alt+F4
        sleep 3
        exit 0
    fi
done
exit 1
TEST
grep -i 'msvcp140.dll.*native' "$log"
grep 'Windows NT 5.1.*KousakaNavigator/' "$log"
if grep -i 'Unhandled page fault' "$log"; then exit 1; fi
