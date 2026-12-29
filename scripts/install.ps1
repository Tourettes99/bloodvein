param(
    [switch]$Elevated = $false,
    [switch]$SkipBuild = $false,
    [switch]$NoStart = $false
)
$ErrorActionPreference = "Stop"

$repoRoot = Split-Path $PSScriptRoot -Parent
$exe = Join-Path $repoRoot "bloodvein.exe"

if (-not $SkipBuild) {
    if (-not (Get-Command blood -ErrorAction SilentlyContinue)) {
        throw "Blood compiler ('blood') not found on PATH. Install from https://github.com/anomalyco/blood/releases and re-run."
    }
    & (Join-Path $repoRoot "build.ps1") -Out $exe
}

if (-not (Test-Path $exe)) {
    throw "bloodvein.exe not found at $exe. Run .\build.ps1 first."
}

$action = New-ScheduledTaskAction -Execute $exe -WorkingDirectory $repoRoot
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit (New-TimeSpan -Seconds 0) `
    -RestartCount 3 `
    -RestartInterval (New-TimeSpan -Minutes 1) `
    -Hidden
$runLevel = if ($Elevated) { "Highest" } else { "Limited" }
$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel $runLevel

Register-ScheduledTask -TaskName "BloodVein" -Action $action -Trigger $trigger -Settings $settings -Principal $principal -Force | Out-Null
Write-Host "Registered Scheduled Task 'BloodVein' (RunLevel=$runLevel)."

if (-not $NoStart) {
    Stop-ScheduledTask -TaskName "BloodVein" -ErrorAction SilentlyContinue
    Stop-Process -Name "bloodvein" -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 400
    Start-ScheduledTask -TaskName "BloodVein"
    Write-Host "BloodVein started in the background! Hotkeys: Ctrl+Alt+B toggle | Ctrl+Alt+V style | Ctrl+Alt+Q quit"
}
