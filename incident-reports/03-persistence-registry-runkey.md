# Incident Report: Persistence via Registry Run Key Modification

## Summary

| Field | Detail |
|-------|--------|
| Date | 2026-03-23 |
| Severity | **High** |
| MITRE ATT&CK | T1547.001 — Boot or Logon Autostart Execution: Registry Run Keys |
| Affected Host | WIN-S7TAQ5US8NU |
| Agent | Wazuh Agent on Windows 11 ARM |

## Detection

- **Rule IDs triggered:** 92302, 92041, 100004 (custom)
- **Detection Source:** Sysmon Event ID 13 (Registry Value Set) and Wazuh agent
- **Alert Descriptions:**
  - Rule 92302 (Level 6): `Registry entry to be executed on next logon was modified`
  - Rule 92041 (Level 10): `Value added to registry key has Base64-like pattern`
  - Rule 100004 (Level 10): `Registry Run Key Modified - Potential Persistence` (custom, MITRE-mapped)

## Investigation

### Telemetry Observed

Sysmon detected a modification to the Windows Registry Run key, which is a well-known persistence mechanism. The `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` key causes specified programs to execute automatically when the user logs in.

Two Wazuh rules fired in sequence:
1. **Rule 92302** detected the Run key modification itself — any write to a Run key is suspicious and warrants investigation.
2. **Rule 92041** flagged the registry value as containing a Base64-like pattern — this is significant because attackers frequently encode payloads in Base64 to evade simple string-based detection.

### Registry Modification Details

| Field | Value |
|-------|-------|
| Registry Key | `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` |
| Value Name | `TestPersistence` |
| Value Data | `calc.exe` |
| Operation | Set Value (create/modify) |
| Process | `reg.exe` |

### Attack Context

This technique is one of the most common persistence mechanisms used by real-world threat actors:

- **APT29 (Cozy Bear)** uses Run keys to maintain access after initial compromise
- **Emotet** installs Run key entries pointing to malicious DLLs
- **Cobalt Strike** beacon persistence often uses this exact registry path

In this simulation, `calc.exe` was used as a benign payload. In a real attack, this would be a malware executable, a PowerShell downloader, or a reverse shell binary.

### Timeline of Events

| Time (UTC) | Event |
|------------|-------|
| 18:30:13 | Reconnaissance commands executed (preceding activity) |
| 18:30:16.704 | Registry Run key value `TestPersistence` created with data `calc.exe` |
| 18:30:16.705 | Wazuh alerts fire: rules 92302, 92041, 100004 |
| 18:30:16+ | Registry value subsequently deleted (cleanup) |

### Indicators of Compromise (IOCs)

- **Registry path:** `HKCU\Software\Microsoft\Windows\CurrentVersion\Run\TestPersistence`
- **Payload:** `calc.exe` (simulated — in production, check hash of actual binary)
- **Tool used:** `reg.exe` (Living Off the Land Binary — LOLBIN)
- **Preceded by:** Reconnaissance activity (same session)

## Response Recommendation

### Immediate Containment
- Remove the malicious registry entry: `reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v TestPersistence /f`
- Identify and quarantine the payload binary
- Isolate the endpoint until full investigation is complete

### Remediation
- Scan the endpoint for additional persistence mechanisms (scheduled tasks, services, startup folders, WMI subscriptions)
- Check other users' Run keys (`HKLM\...\Run` for machine-wide persistence)
- Review Sysmon logs for the source of the payload binary (how it was dropped)
- Reset all credentials used on the compromised endpoint

### Prevention
- Monitor all Run key modifications with Sysmon Event ID 13 + alerting rules
- Implement application whitelisting to prevent unauthorized executables from running at logon
- Use Group Policy to restrict registry modification permissions
- Deploy behavioral EDR that flags new autostart entries

## Lessons Learned

- **Persistence is where attackers become durable.** If an attacker can establish persistence, they survive reboots, credential resets, and patch cycles. Detecting persistence is one of the highest-value capabilities a SOC can have.
- **Sysmon Event ID 13 is critical.** Without registry monitoring, this modification would be completely invisible. Standard Windows Security logs do not capture registry value changes at this granularity.
- **The registry modification came immediately after reconnaissance.** The attack chain was: access → discovery → persistence. Understanding this sequence helps analysts recognize when an alert is part of a larger compromise rather than an isolated event.
