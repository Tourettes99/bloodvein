param(
    [switch]$Elevated = $false,
    [switch]$NoStart = $false
)
$ErrorActionPreference = "Stop"
& (Join-Path $PSScriptRoot "scripts\install.ps1") -Elevated:$Elevated -SkipBuild -NoStart:$NoStart
