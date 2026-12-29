param(
    [switch]$Opt = $true,
    [string]$Out = ".\bloodvein.exe"
)
$ErrorActionPreference = "Stop"

if (-not (Get-Command blood -ErrorAction SilentlyContinue)) {
    throw "Blood compiler ('blood') not found on PATH. Install from https://github.com/anomalyco/blood/releases"
}

function Find-LatestDir([string]$Base, [string]$Filter = "*") {
    if (-not (Test-Path $Base)) { return $null }
    $dirs = Get-ChildItem -Path $Base -Directory -Filter $Filter -ErrorAction SilentlyContinue |
        Sort-Object { [version]($_.Name -replace '[^0-9.]', '0' -replace '^\.*|\.*$', '') } -Descending -ErrorAction SilentlyContinue
    if ($dirs -and $dirs.Count -gt 0) { return $dirs[0].FullName }
    $dirs = Get-ChildItem -Path $Base -Directory -Filter $Filter -ErrorAction SilentlyContinue | Sort-Object Name -Descending
    if ($dirs -and $dirs.Count -gt 0) { return $dirs[0].FullName }
    return $null
}

# Auto-detect MSVC Build Tools / Visual Studio (unless LIB/INCLUDE already configured)
if (-not $env:LIB -or -not ($env:LIB -match "ucrt")) {
    $msvc = $null
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path $vswhere) {
        $vsPath = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath 2>$null
        if ($vsPath) {
            $cand = Find-LatestDir (Join-Path $vsPath "VC\Tools\MSVC")
            if ($cand -and (Test-Path (Join-Path $cand "lib\x64"))) { $msvc = $cand }
        }
    }
    if (-not $msvc) {
        $vsRoots = @(
            "${env:ProgramFiles(x86)}\Microsoft Visual Studio\2022\BuildTools",
            "${env:ProgramFiles}\Microsoft Visual Studio\2022\BuildTools",
            "${env:ProgramFiles}\Microsoft Visual Studio\2022\Community",
            "${env:ProgramFiles}\Microsoft Visual Studio\2022\Professional",
            "${env:ProgramFiles}\Microsoft Visual Studio\2022\Enterprise",
            "${env:ProgramFiles}\Microsoft Visual Studio\18\Enterprise",
            "${env:ProgramFiles}\Microsoft Visual Studio\18\Community"
        )
        foreach ($root in $vsRoots) {
            $cand = Find-LatestDir (Join-Path $root "VC\Tools\MSVC")
            if ($cand -and (Test-Path (Join-Path $cand "lib\x64"))) {
                $msvc = $cand
                break
            }
        }
    }
    $sdkRoot = "${env:ProgramFiles(x86)}\Windows Kits\10"
    $sdkVerDir = Find-LatestDir (Join-Path $sdkRoot "Lib") "10.*"
    if (-not $msvc) {
        throw "MSVC C++ Build Tools (x64) not found. Install 'Desktop development with C++' or run from a Visual Studio Developer PowerShell."
    }
    if (-not $sdkVerDir) {
        throw "Windows 10/11 SDK not found under $sdkRoot\Lib. Install the Windows SDK via Visual Studio Installer."
    }
    $ver = Split-Path $sdkVerDir -Leaf
    $env:LIB = "$msvc\lib\x64;$sdkRoot\Lib\$ver\ucrt\x64;$sdkRoot\Lib\$ver\um\x64"
    $env:INCLUDE = "$msvc\include;$sdkRoot\Include\$ver\ucrt;$sdkRoot\Include\$ver\um;$sdkRoot\Include\$ver\shared"
    Write-Host "Using MSVC: $msvc | Windows SDK: $ver"
}

Push-Location $PSScriptRoot
try {
    $optArg = if ($Opt) { @("--opt", "3") } else { @() }
    blood build bloodvein.main @optArg -o $Out
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
} finally {
    Pop-Location
}
Write-Host "Built $Out successfully!"
