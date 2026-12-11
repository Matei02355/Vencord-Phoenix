# Install the Vencord-Phoenix DEVELOPMENT build (Windows).
# Copies the dev bundle into %APPDATA%\Vencord\dist and patches classic
# Discord with VENCORD_DEV_INSTALL=1 so the Installer never overwrites
# your local dev files with the stable release.
#
# Usage:  .\install-dev.ps1 [C:\path\to\Discord]
param([string]$DiscordPath = "")
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$DistDir = Join-Path $env:APPDATA "Vencord\dist"
Write-Host "==> Installing dev bundle -> $DistDir"
New-Item -ItemType Directory -Force -Path $DistDir | Out-Null
Copy-Item dist-desktop\patcher.js, dist-desktop\preload.js, dist-desktop\vencordDesktopMain.js, `
          dist-desktop\vencordDesktopPreload.js, dist-desktop\vencordDesktopRenderer.js, `
          dist-desktop\vencordDesktopRenderer.css, dist-web\renderer.js, dist-web\renderer.css `
          $DistDir -Force
Set-Content -Path (Join-Path $DistDir "package.json") -Value '{"name":"vencord-dev"}' -Encoding UTF8

$Installer = $env:INSTALLER
if (-not $Installer) {
  foreach ($cand in @("..\installer\VencordInstallerCli-windows-amd64.exe",
                      "..\installer\VencordInstallerCli-windows-arm64.exe")) {
    if (Test-Path $cand) { $Installer = $cand; break }
  }
}
if (-not $Installer) { throw "Installer CLI not found. Set `$env:INSTALLER to its path and re-run." }

Write-Host "==> Patching Discord (dev install) with $Installer"
$env:VENCORD_DEV_INSTALL = "1"
if ($DiscordPath) { & $Installer --install --location $DiscordPath }
else { & $Installer --install }
if ($LASTEXITCODE -ne 0) { throw "Installer failed with exit code $LASTEXITCODE" }
Write-Host "==> Done. Restart Discord: Settings -> Vencord shows '(Dev)', HelloPhoenixDev is in the plugin list."
