<#
.SYNOPSIS
    Build the AppGallery-ready release .app: hvigor performs the signing itself,
    using an encrypted signing material generated from _cache/release.

.DESCRIPTION
    DevEco normally encrypts signing passwords on the GUI side. This project
    reproduces that scheme (scripts/gen-sign-material.mjs) and writes
    .sign/sign-config.json5, which hvigor gives priority over build-profile.json5.
    Then `hvigorw --mode project -p product=release -p buildMode=release assembleApp`
    produces build/outputs/release/HarmonyPyIDE-release-signed.app.

    Signing material (outside the repo):
      <workspace>\_cache\release\password.txt
      <workspace>\_cache\release\harmony-pyide.p12
      <workspace>\_cache\release\dl\harmony-pythonide-release.cer
      <workspace>\_cache\release\dl\harmony-pythonide-releaseRelease.p7b

.EXAMPLE
    powershell -File scripts\build-release.ps1
#>
param(
    [string]$ProjectDir = (Split-Path -Parent $PSScriptRoot),
    [string]$DevEcoHome = 'D:\DevEco Studio'
)

$ErrorActionPreference = 'Stop'
$wsRoot = Split-Path -Parent $ProjectDir
$rel = Join-Path $wsRoot '_cache\release'
$node = Join-Path $DevEcoHome 'tools\node\node.exe'
if (-not (Test-Path $node)) { $node = 'node' }
$java = Join-Path $DevEcoHome 'jbr\bin\java.exe'
$signJar = Join-Path $DevEcoHome 'sdk\default\openharmony\toolchains\lib\hap-sign-tool.jar'

Write-Host '== generate encrypted signing material ==' -ForegroundColor Cyan
& $node (Join-Path $ProjectDir 'scripts\gen-sign-material.mjs') $rel $ProjectDir
if ($LASTEXITCODE -ne 0) { throw "gen-sign-material failed (exit $LASTEXITCODE)" }

$env:JAVA_HOME = Join-Path $DevEcoHome 'jbr'
$env:NODE_HOME = Join-Path $DevEcoHome 'tools\node'
$env:DEVECO_SDK_HOME = Join-Path $DevEcoHome 'sdk'
$env:Path = (Join-Path $DevEcoHome 'jbr\bin') + ';' + (Join-Path $DevEcoHome 'tools\node') + ';' + (Join-Path $DevEcoHome 'tools\ohpm\bin') + ';' + (Join-Path $DevEcoHome 'tools\hvigor\bin') + ';' + $env:Path

Push-Location $ProjectDir
try {
    Write-Host '== hvigorw assembleApp (release, signed by hvigor) ==' -ForegroundColor Cyan
    & (Join-Path $DevEcoHome 'tools\hvigor\bin\hvigorw.bat') --mode project -p product=release -p buildMode=release assembleApp --no-daemon
    if ($LASTEXITCODE -ne 0) { throw "assembleApp failed (exit $LASTEXITCODE)" }
}
finally {
    Pop-Location
}

$app = Join-Path $ProjectDir 'build\outputs\release\HarmonyPyIDE-release-signed.app'
if (-not (Test-Path $app)) { throw "release .app not found: $app" }

Write-Host '== verify signature ==' -ForegroundColor Cyan
$prevEA = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
$v = & $java -jar $signJar verify-app -inFile $app -outCertChain (Join-Path $rel 'out\verify-chain.cer') -outProfile (Join-Path $rel 'out\verify-profile.p7b') 2>&1 | Out-String
$verifyExit = $LASTEXITCODE
$ErrorActionPreference = $prevEA
Write-Host (($v -split "`n" | Select-Object -Last 3) -join "`n")
if ($verifyExit -ne 0) { throw "verify-app failed (exit $verifyExit)" }

Write-Host '== release artifact ==' -ForegroundColor Cyan
Get-Item $app | Select-Object FullName,Length,LastWriteTime | Format-List | Out-String
