<#
.SYNOPSIS
    Build + sign the RELEASE HAP with the AppGallery (AGC) release certificate.

.DESCRIPTION
    hvigor's build-profile.json5 expects DevEco-encrypted passwords (>=32 chars),
    so a plain password cannot be used there. This script therefore:
      1. builds the release HAP with buildMode=release (unsigned output),
      2. signs it with hap-sign-tool.jar using the AGC certificate + .p7b profile,
      3. verifies the signature chain.

    Signing material lives outside the repo:
      <workspace>\_cache\release\password.txt
      <workspace>\_cache\release\harmony-pyide.p12
      <workspace>\_cache\release\dl\harmony-pythonide-release.cer
      <workspace>\_cache\release\dl\harmony-pythonide-releaseRelease.p7b

.EXAMPLE
    powershell -File scripts\build-release.ps1
#>
param(
    [string]$ProjectDir = (Split-Path -Parent $PSScriptRoot),
    [string]$StorePassword = ''
)

$ErrorActionPreference = 'Stop'
$wsRoot = Split-Path -Parent $ProjectDir
$rel = Join-Path $wsRoot '_cache\release'
$bp = Join-Path $ProjectDir 'build-profile.json5'
$java = 'D:\DevEco Studio\jbr\bin\java.exe'
$signJar = 'D:\DevEco Studio\sdk\default\openharmony\toolchains\lib\hap-sign-tool.jar'

if ($StorePassword.Length -eq 0) {
    $pf = Join-Path $rel 'password.txt'
    if (-not (Test-Path $pf)) { throw "password file not found: $pf" }
    $StorePassword = (Get-Content $pf -Raw).Trim()
}
$cert = Join-Path $rel 'dl\harmony-pythonide-release.cer'
$profile = Join-Path $rel 'dl\harmony-pythonide-releaseRelease.p7b'
$keystore = Join-Path $rel 'harmony-pyide.p12'
foreach ($p in @($bp, $cert, $profile, $keystore, $signJar)) {
    if (-not (Test-Path $p)) { throw "missing file: $p" }
}

$certJson = $cert.Replace('\', '\\')
$profileJson = $profile.Replace('\', '\\')
$keystoreJson = $keystore.Replace('\', '\\')
$pwdJson = $StorePassword.Replace('\', '\\')

Write-Host '== inject release signing config (build only) ==' -ForegroundColor Cyan
Copy-Item $bp ($bp + '.bak') -Force
try {
    # Read as UTF-8 explicitly: Windows PowerShell 5.1 decodes BOM-less files as ANSI (GBK)
    # and mangles the Chinese comments, which breaks the JSON5 structure.
    $text = [System.IO.File]::ReadAllText($bp, [System.Text.Encoding]::UTF8)
    $text = $text.Replace('__RELEASE_CERT_PATH__', $certJson)
    $text = $text.Replace('__RELEASE_PROFILE_PATH__', $profileJson)
    $text = $text.Replace('__RELEASE_STORE_PATH__', $keystoreJson)
    $text = $text.Replace('__RELEASE_KEY_PASSWORD__', $pwdJson)
    $text = $text.Replace('__RELEASE_STORE_PASSWORD__', $pwdJson)
    # hvigor needs DevEco-encrypted passwords; let the build use the debug signing
    # config (it only produces the unsigned HAP we re-sign below).
    $text = $text.Replace('"signingConfig": "release"', '"signingConfig": "default"')
    [System.IO.File]::WriteAllText($bp, $text, (New-Object System.Text.UTF8Encoding($false)))
    & (Join-Path $ProjectDir 'scripts\build-hap.ps1') -ProjectDir $ProjectDir -Mode release -Product release
    if ($LASTEXITCODE -ne 0) { throw "release build failed (exit $LASTEXITCODE)" }
}
finally {
    if (Test-Path ($bp + '.bak')) { Move-Item ($bp + '.bak') $bp -Force }
}

Write-Host '== sign with AGC release certificate ==' -ForegroundColor Cyan
$unsigned = Get-ChildItem (Join-Path $ProjectDir 'entry\build\release') -Recurse -Filter '*unsigned.hap' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
if ($null -eq $unsigned) { throw 'unsigned release HAP not found' }
$outDir = Join-Path $rel 'out'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$outHap = Join-Path $outDir 'entry-release-signed.hap'
$prevEA = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
$signOut = & $java -jar $signJar sign-app -mode localSign -keyAlias 'harmonypyide' -keyPwd $StorePassword `
    -appCertFile $cert -profileFile $profile -inFile $unsigned.FullName -signAlg 'SHA256withECDSA' `
    -keystoreFile $keystore -keystorePwd $StorePassword -outFile $outHap -signCode 1 2>&1 | Out-String
$signExit = $LASTEXITCODE
$ErrorActionPreference = $prevEA
Write-Host (($signOut -split "`n" | Select-Object -Last 3) -join "`n")
if ($signExit -ne 0 -or -not (Test-Path $outHap)) { throw "sign-app failed (exit $signExit)" }

Write-Host '== verify signature ==' -ForegroundColor Cyan
$vChain = Join-Path $outDir 'verify-chain.cer'
$vProfile = Join-Path $outDir 'verify-profile.p7b'
$prevEA = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
$verifyOut = & $java -jar $signJar verify-app -inFile $outHap -outCertChain $vChain -outProfile $vProfile 2>&1 | Out-String
$verifyExit = $LASTEXITCODE
$ErrorActionPreference = $prevEA
Write-Host (($verifyOut -split "`n" | Select-Object -Last 4) -join "`n")
if ($verifyExit -ne 0) { throw "verify-app failed (exit $verifyExit)" }

Write-Host '== release artifact ==' -ForegroundColor Cyan
Get-Item $outHap | Select-Object FullName,Length,LastWriteTime | Format-List | Out-String
