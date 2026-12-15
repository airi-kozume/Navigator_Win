#!/bin/bash
# Local test CA exists only inside a disposable profile. Never touch host trust.
set -euo pipefail
bin=$(realpath "$1")
tools=$(realpath "$(dirname "$0")/../build/windows-x86/dist/bin")
rt=$(realpath "$2")
tmp=$(mktemp -d)
echo "$tmp"
cd "$tmp"
export WINEPREFIX=$tmp/wine
export WINEDEBUG=fixme-all,+loaddll
export WINEDLLOVERRIDES='mscoree,mshtml=;msvcp140,concrt140,vcruntime140=n'
wineboot -i >init.log 2>&1
# Model installed x86 VC libraries only in this newly created Wine prefix.
cp "$rt"/{msvcp140,concrt140,vcruntime140}.dll "$WINEPREFIX/drive_c/windows/syswow64/"
wine reg add 'HKCU\Software\Wine\AppDefaults\kousaka-navigator.exe' /v Version /d winxp /f >>init.log 2>&1
openssl req -x509 -newkey rsa:2048 -nodes -keyout ca.key -out ca.pem -subj /CN=NavigatorTemporaryCA -days 1 2>cert.log
echo 'subjectAltName=DNS:localhost' > leaf.ext
echo 'extendedKeyUsage=serverAuth' >> leaf.ext
openssl req -newkey rsa:2048 -nodes -keyout leaf.key -out leaf.csr -subj /CN=127.0.0.1 2>>cert.log
openssl x509 -req -in leaf.csr -CA ca.pem -CAkey ca.key -CAcreateserial -out leaf.pem -days 1 -extfile leaf.ext 2>>cert.log
cat ca.pem >> leaf.pem
python3 -u - <<'PY' >server.log 2>&1 &
from http.server import HTTPServer,SimpleHTTPRequestHandler
import ssl
class Test(SimpleHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header('Content-Type','text/html')
        self.send_header("Connection","close")
        self.end_headers()
        self.wfile.write(b'<script>document.title="NavigatorTLSOK"</script>')
class TestServer(HTTPServer):
    def get_request(self):
        try: return super().get_request()
        except Exception as e:
            print(repr(e),flush=True)
            raise
server=TestServer(('127.0.0.1',0),Test)
ctx=ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain('leaf.pem','leaf.key')
server.socket=ctx.wrap_socket(server.socket,server_side=True)
print(server.server_port)
server.serve_forever()
PY
server=$!
trap 'kill "$server" 2>/dev/null || true' EXIT
sleep 1
port=$(head -1 server.log)
for scenario in trusted wronghost untrusted; do
    profile="$WINEPREFIX/drive_c/$scenario"
    mkdir "$profile"
    export WINEDEBUG=fixme-all
    echo "starting $scenario"

    wine "$tools/certutil.exe" -N --empty-password -d "sql:C:/$scenario"
    if [[ $scenario != untrusted ]]; then
        wine "$tools/certutil.exe" -A -d "sql:C:/$scenario" -n isolated -t 'C,,' -i ca.pem
    fi
    export WINEDEBUG=fixme-all,+loaddll
    host=localhost
    if [[ $scenario == wronghost ]]; then host=127.0.0.1; fi
    echo 'user_pref("network.proxy.type", 0);' > "$profile/user.js"
    echo 'user_pref("browser.shell.checkDefaultBrowser", false);' >> "$profile/user.js"
    start=$(wc -l < server.log)
    wine "$bin/kousaka-navigator.exe" -no-remote -profile "C:/$scenario" "https://$host:$port/$scenario" >"$scenario.log" 2>&1 &

    for attempt in {1..40}; do
        sleep 1
        title=$(xdotool search --onlyvisible --name 'Kousaka Navigator' getwindowname %@ 2>/dev/null || true)
        [[ $title =~ NavigatorTLSOK|[Ss]ecure|[Tt]rusted|[Cc]ertificate|Problem ]] && break
    done
    python3 -c "from PIL import ImageGrab; ImageGrab.grab().save('$scenario.png')"
    echo "$scenario $title"
    xdotool key alt+F4
    sleep 4
    if [[ $scenario == trusted ]]; then
        [[ $title == *NavigatorTLSOK* ]]
    else
        [[ $title =~ [Ss]ecure|[Tt]rusted|[Cc]ertificate|Problem && $title != *NavigatorTLSOK* ]]
        alert=ALERT_UNKNOWN_CA
        if [[ $scenario == wronghost ]]; then alert=ALERT_BAD_CERTIFICATE; fi
        tail -n "+$((start+1))" server.log | grep "$alert"
        ! grep -q "GET /$scenario" server.log || exit 1
    fi
done
grep -i 'msvcp140.dll.*native' trusted.log
