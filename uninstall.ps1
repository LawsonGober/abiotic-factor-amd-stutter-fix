$ErrorActionPreference = "Stop"
$root   = Split-Path -Parent $MyInvocation.MyCommand.Path
$cfgDir = Join-Path $env:LOCALAPPDATA "AbioticFactor\Saved\Config\Windows"
$bakDir = Join-Path $root "backups"

foreach ($name in @("Engine.ini", "Scalability.ini")) {
    $dst = Join-Path $cfgDir $name
    $bak = Join-Path $bakDir "$name.orig"
    if (Test-Path $dst) {
        Set-ItemProperty -Path $dst -Name IsReadOnly -Value $false
    }
    if (Test-Path $bak) {
        Copy-Item $bak $dst -Force
        Write-Host "Restored original $name from backup." -ForegroundColor Green
    } elseif (Test-Path $dst) {
        Remove-Item $dst -Force
        Write-Host "Removed $dst" -ForegroundColor Cyan
    } else {
        Write-Host "$name was not present." -ForegroundColor DarkGray
    }
}

Write-Host "Rollback complete." -ForegroundColor Green
