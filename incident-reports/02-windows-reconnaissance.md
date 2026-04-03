# Incident Report: Windows Reconnaissance Activity

## Summary

| Field | Detail |
|-------|--------|
| Date | 2026-03-23 |
| Severity | **Medium** |
| MITRE ATT&CK | T1082 — System Information Discovery, T1016 — System Network Configuration Discovery, T1059.001 — PowerShell |
| Affected Host | WIN-S7TAQ5US8NU |
| Agent | Wazuh Agent on Windows 11 ARM |

## Detection

- **Rule IDs triggered:** 92031, 92033, 100002 (custom)
- **Detection Source:** Sysmon Event ID 1 (Process Creation) via Wazuh agent
- **Alert Descriptions:**
  - Rule 92031 (Level 3): `Discovery activity executed`
  - Rule 92033 (Level 3): `Discovery activity spawned via PowerShell execution`
  - Rule 100002 (Level 8): `Windows Reconnaissance Command Detected` (custom, MITRE-mapped)

## Investigation

### Telemetry Observed

Multiple discovery commands were executed in rapid succession from a PowerShell session on the Windows endpoint. Sysmon captured each process creation event (Event ID 1) with full command-line arguments, parent process information, and user context.

The commands executed represent a classic post-compromise reconnaissance pattern — an attacker who has gained shell access enumerating the system to understand their position before escalating privileges or moving laterally.

### Commands Observed

| Command | Purpose | MITRE Technique |
|---------|---------|----------------|
| `whoami /all` | Identify current user, privileges, group memberships | T1033 — System Owner/User Discovery |
| `net user` | Enumerate local user accounts | T1087.001 — Local Account Discovery |
| `net localgroup administrators` | Identify admin accounts for privilege escalation | T1087.001 — Local Account Discovery |
| `systeminfo` | OS version, hotfixes, architecture — used to find exploits | T1082 — System Information Discovery |
| `ipconfig /all` | Network configuration, DNS servers, domain membership | T1016 — System Network Configuration Discovery |
| `tasklist` | Running processes — identify security tools to evade | T1057 — Process Discovery |
| `netstat -ano` | Active connections, listening ports — find lateral movement targets | T1049 — System Network Connections Discovery |

### Timeline of Events

| Time (UTC) | Event |
|------------|-------|
| 18:30:06 | Windows Logon Success recorded |
| 18:30:13 | First recon commands begin (`whoami`, `net user`, etc.) |
| 18:30:13–18:30:16 | All 7 commands executed within 3 seconds |
| 18:30:16 | Registry modification detected (separate persistence event) |

### Indicators of Compromise (IOCs)

- **Parent process:** PowerShell.exe
- **Execution pattern:** 7 discovery commands in < 3 seconds — consistent with scripted/automated execution, not manual admin work
- **User context:** Local user session

## Response Recommendation

### Immediate Containment
- Isolate the affected endpoint from the network
- Terminate the suspicious PowerShell session
- Capture a memory dump for forensic analysis before remediation

### Remediation
- Investigate how the attacker gained shell access (initial access vector)
- Review Windows Event logs for prior suspicious activity
- Check for any additional persistence mechanisms (scheduled tasks, services, registry keys)
- Reset credentials for the compromised user account

### Prevention
- Implement PowerShell Constrained Language Mode on endpoints
- Enable PowerShell Script Block Logging (Event ID 4104) for deeper visibility
- Deploy application whitelisting to prevent unauthorized command execution
- Use endpoint detection and response (EDR) with behavioral analysis

## Lessons Learned

- **Sysmon is essential for Windows detection.** Without Sysmon Event ID 1 capturing full command lines, these recon commands would be invisible in standard Windows Event Logs.
- **Speed of execution is a key indicator.** Seven commands in 3 seconds is not human behavior — this pattern alone is suspicious and could be used as an additional detection signal.
- **Individual commands are benign; the pattern is malicious.** Any admin might run `ipconfig`. Running `whoami`, `net user`, `systeminfo`, `ipconfig`, `tasklist`, and `netstat` in rapid succession is a textbook attack pattern. Detection rules should account for command sequences, not just individual commands.
