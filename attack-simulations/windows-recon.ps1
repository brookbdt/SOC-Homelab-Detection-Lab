# Windows Reconnaissance Simulation
# MITRE ATT&CK: T1082, T1016, T1033, T1087.001, T1057, T1049
#
# Purpose: Simulate post-compromise reconnaissance commands that an
# attacker would run after gaining shell access to a Windows endpoint.
#
# Run in: PowerShell (as current user)
#
# Expected Wazuh alerts:
#   - Rule 92031: Discovery activity executed
#   - Rule 92033: Discovery activity spawned via PowerShell
#   - Rule 100002: Custom Windows Reconnaissance detection

Write-Host "[*] Starting Windows Reconnaissance Simulation" -ForegroundColor Yellow
Write-Host "[*] MITRE ATT&CK: T1082, T1016, T1033, T1087, T1057, T1049" -ForegroundColor Yellow
Write-Host ""

# T1033 - System Owner/User Discovery
Write-Host "[1/7] whoami /all — Enumerating current user and privileges" -ForegroundColor Cyan
whoami /all
Start-Sleep -Seconds 1

# T1087.001 - Local Account Discovery
Write-Host "[2/7] net user — Enumerating local user accounts" -ForegroundColor Cyan
net user
Start-Sleep -Seconds 1

# T1087.001 - Local Account Discovery (admin group)
Write-Host "[3/7] net localgroup administrators — Identifying admin accounts" -ForegroundColor Cyan
net localgroup administrators
Start-Sleep -Seconds 1

# T1082 - System Information Discovery
Write-Host "[4/7] systeminfo — Gathering OS, hotfix, and hardware info" -ForegroundColor Cyan
systeminfo
Start-Sleep -Seconds 1

# T1016 - System Network Configuration Discovery
Write-Host "[5/7] ipconfig /all — Enumerating network configuration" -ForegroundColor Cyan
ipconfig /all
Start-Sleep -Seconds 1

# T1057 - Process Discovery
Write-Host "[6/7] tasklist — Enumerating running processes" -ForegroundColor Cyan
tasklist
Start-Sleep -Seconds 1

# T1049 - System Network Connections Discovery
Write-Host "[7/7] netstat -ano — Enumerating active network connections" -ForegroundColor Cyan
netstat -ano

Write-Host ""
Write-Host "[*] Reconnaissance simulation complete." -ForegroundColor Green
Write-Host "[*] Check Wazuh dashboard for rules 92031, 92033, 100002" -ForegroundColor Green
