# Windows Persistence Simulation
# MITRE ATT&CK: T1053.005, T1547.001
#
# Purpose: Simulate attacker persistence techniques by creating a
# scheduled task and modifying Registry Run keys. All changes are
# cleaned up automatically after detection.
#
# Run in: PowerShell (as Administrator for scheduled tasks)
#
# Expected Wazuh alerts:
#   - Rule 92302: Registry Run key modification
#   - Rule 92041: Base64-like pattern in registry
#   - Rule 100003: Custom Scheduled Task detection
#   - Rule 100004: Custom Registry Run Key detection

Write-Host "[*] Starting Persistence Simulation" -ForegroundColor Yellow
Write-Host "[*] MITRE ATT&CK: T1053.005, T1547.001" -ForegroundColor Yellow
Write-Host ""

# --- T1053.005 - Scheduled Task ---
Write-Host "[1/4] Creating scheduled task 'EvilTask' (T1053.005)" -ForegroundColor Cyan
schtasks /create /tn "EvilTask" /tr "calc.exe" /sc daily /st 12:00 /f
Start-Sleep -Seconds 3

Write-Host "[2/4] Removing scheduled task 'EvilTask' (cleanup)" -ForegroundColor Cyan
schtasks /delete /tn "EvilTask" /f
Start-Sleep -Seconds 2

# --- T1547.001 - Registry Run Keys ---
Write-Host "[3/4] Adding Registry Run key 'TestPersistence' (T1547.001)" -ForegroundColor Cyan
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v TestPersistence /t REG_SZ /d "calc.exe" /f
Start-Sleep -Seconds 3

Write-Host "[4/4] Removing Registry Run key 'TestPersistence' (cleanup)" -ForegroundColor Cyan
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v TestPersistence /f

Write-Host ""
Write-Host "[*] Persistence simulation complete." -ForegroundColor Green
Write-Host "[*] Check Wazuh dashboard for rules 92302, 92041, 100003, 100004" -ForegroundColor Green
