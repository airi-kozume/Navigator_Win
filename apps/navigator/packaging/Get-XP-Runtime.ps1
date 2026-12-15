# Run on a modern Windows host, then take the saved installer to XP.
# Never run the downloaded installer automatically.
[CmdletBinding()]
param([string]$Destination = $PSScriptRoot)
$ErrorActionPreference = 'Stop'
$hash = 'D305BAA965C9CD1B44EBCD53635EE9ECC6D85B54210E2764C8836F4E9DEFA345'
$url = "https://download.visualstudio.microsoft.com/download/pr/c168313d-1754-40d4-8928-18632c2e2a71/$hash/VC_redist.x86.exe"
$target = Join-Path $Destination 'VC_redist.x86.exe'
$tmp = [IO.Path]::GetTempFileName()
try {
    $file = $target
    if (!(Test-Path -LiteralPath $target)) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest -Uri $url -UseBasicParsing -OutFile $tmp
        $file = $tmp
    }
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $hash) {
        throw 'Wrong installer SHA-256. Do not run it.'
    }
    $signature = Get-AuthenticodeSignature -LiteralPath $file
    if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'CN=Microsoft Corporation,') {
        throw 'Microsoft signature could not be verified.'
    }
    if ($file -eq $tmp) { [IO.File]::Copy($tmp, $target, $false) }
    Write-Host "Verified Microsoft VC++ 14.27 x86. Copy to XP and run there: $target"
} finally {
    [IO.File]::Delete($tmp)
}
