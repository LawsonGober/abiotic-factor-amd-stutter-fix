$ErrorActionPreference = "Stop"
$root   = Split-Path -Parent $MyInvocation.MyCommand.Path
$cfgDir = Join-Path $env:LOCALAPPDATA "AbioticFactor\Saved\Config\Windows"
$bakDir = Join-Path $root "backups"

if (-not (Test-Path $cfgDir)) {
    New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
}
New-Item -ItemType Directory -Force -Path $bakDir | Out-Null

foreach ($name in @("Engine.ini", "Scalability.ini")) {
    $dst = Join-Path $cfgDir $name
    $bak = Join-Path $bakDir "$name.orig"
    if (Test-Path $dst) {
        Set-ItemProperty -Path $dst -Name IsReadOnly -Value $false
        if (-not (Test-Path $bak)) {
            Copy-Item $dst $bak -Force
            Write-Host "Backed up existing $name -> $bak" -ForegroundColor Cyan
        }
    }
    Copy-Item (Join-Path $root "config\$name") $dst -Force
    # Mark Read-Only so Abiotic Factor (UE 5.4.4) does not prune/delete the file on exit
    Set-ItemProperty -Path $dst -Name IsReadOnly -Value $true
    Write-Host "Installed (Read-Only) $name -> $dst" -ForegroundColor Green
}

Write-Host ""
Write-Host "Install complete! To roll back cleanly at any time, run: .\uninstall.ps1" -ForegroundColor Yellow
