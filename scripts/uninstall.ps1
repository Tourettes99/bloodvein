$ErrorActionPreference = "Stop"

Stop-ScheduledTask -TaskName "BloodVein" -ErrorAction SilentlyContinue
Stop-Process -Name "bloodvein" -Force -ErrorAction SilentlyContinue
if (Get-ScheduledTask -TaskName "BloodVein" -ErrorAction SilentlyContinue) {
    Unregister-ScheduledTask -TaskName "BloodVein" -Confirm:$false
    Write-Host "Removed Scheduled Task 'BloodVein' and stopped BloodVein."
} else {
    Write-Host "Scheduled Task 'BloodVein' was not registered."
}
