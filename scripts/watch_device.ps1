# Real-time USB & Mode Watcher for Mobile Technicians
# Polls USB PnP, ADB, Fastboot, and Qualcomm EDL (9008) every 1 second

$adb = "C:\ADB\adb.exe"
$fastboot = "C:\ADB\fastboot.exe"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  TECHNICIAN USB MODE & DEVICE WATCHER" -ForegroundColor Cyan
Write-Host "  Monitoring for Fastboot, ADB, Recovery, MTP, EDL 9008..." -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$lastState = ""

for ($i = 0; $i -lt 30; $i++) {
    $currentState = ""

    # 1. Check ADB
    $adbOut = (& $adb devices -l 2>&1 | Out-String).Trim()
    $adbLines = $adbOut -split "`n" | Where-Object { $_ -match "^\S+\s+(device|recovery|unauthorized|offline)" -and $_ -notmatch "192\.168\." }
    if ($adbLines) {
        $currentState += "[ADB DETECTED] " + ($adbLines -join "; ") + "`n"
    }

    # 2. Check Fastboot
    $fbOut = (& $fastboot devices 2>&1 | Out-String).Trim()
    if ($fbOut -and $fbOut -match "^\S+\s+fastboot") {
        $currentState += "[FASTBOOT DETECTED] $fbOut`n"
    }

    # 3. Check Qualcomm EDL (9008) or COM Ports
    $edl = Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like "*05C6&PID_9008*" -or $_.FriendlyName -like "*QDLoader*" -or $_.FriendlyName -like "*9008*" }
    if ($edl) {
        $currentState += "[QUALCOMM EDL 9008 DETECTED] $($edl.FriendlyName) ($($edl.InstanceId))`n"
    }

    # 4. Check MTP / Portable Storage
    $wpd = Get-PnpDevice -PresentOnly -Class WPD -ErrorAction SilentlyContinue
    if ($wpd) {
        $currentState += "[STORAGE / MTP DETECTED] $($wpd.FriendlyName)`n"
    }

    # 5. Check Android USB PnP
    $usb = Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like "*VID_18D1*" -or $_.InstanceId -like "*VID_22D9*" }
    if ($usb) {
        $usbNames = ($usb | Select-Object -ExpandProperty FriendlyName) -join ", "
        $usbIds = ($usb | Select-Object -ExpandProperty InstanceId) -join ", "
        $currentState += "[USB HARDWARE] $usbNames ($usbIds)`n"
    }

    if ($currentState -ne $lastState) {
        $timestamp = (Get-Date).ToString("HH:mm:ss")
        Write-Host "`n[$timestamp] State Change Detected:" -ForegroundColor Yellow
        Write-Host $currentState -ForegroundColor Green
        $lastState = $currentState
    }

    Start-Sleep -Seconds 1
}

Write-Host "`nMonitoring window ended." -ForegroundColor Gray
