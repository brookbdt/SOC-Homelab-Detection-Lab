# Incident Report: SSH Brute Force Attack

## Summary

| Field | Detail |
|-------|--------|
| Date | 2026-03-24 |
| Severity | **High** |
| MITRE ATT&CK | T1110 — Brute Force |
| Affected Host | ubuntu-soc (192.168.65.6) |
| Agent | Wazuh Agent on Ubuntu 24.04 |

## Detection

- **Rule IDs triggered:** 5710, 5503, 5551, 5712, 100001 (custom)
- **Detection Source:** `/var/log/auth.log` via Wazuh agent
- **Alert Descriptions:**
  - Rule 5710 (Level 5): `sshd: Attempt to login using a non-existent user`
  - Rule 5503 (Level 5): `PAM: User login failed`
  - Rule 5551 (Level 10): `PAM: Multiple failed logins in a small period of time`
  - Rule 5712 (Level 10): `sshd: brute force trying to get access to the system`
  - Rule 100001 (Level 10): `SSH Brute Force Detected: Multiple failed logins` (custom, MITRE-mapped)

## Investigation

### Telemetry Observed

The Wazuh SIEM received 88 events from the ubuntu-soc agent within a 30-second window, all related to SSH authentication failures. The events fell into three categories:

1. **Failed login attempts with non-existent user** — `fakeuser` does not exist on the system. Repeated attempts to authenticate as this user indicate automated credential guessing.

2. **PAM authentication failures** — The PAM subsystem logged corresponding failures for each SSH attempt, confirming the authentication was rejected at the OS level.

3. **Brute force correlation** — Wazuh's built-in rule 5712 correlated the volume of failed attempts and flagged it as a brute force attack. The custom rule 100001 also triggered based on frequency (>5 failures in 120 seconds).

### Timeline of Events

| Time (UTC) | Event |
|------------|-------|
| 01:33:09 | First failed SSH login for user `fakeuser` from source IP |
| 01:33:09–01:33:55 | 20 consecutive failed login attempts over ~46 seconds |
| 01:33:13 | Rule 5712 fires: brute force detected |
| 01:33:29 | Rule 5551 fires: multiple PAM failures in small window |
| 01:33:55 | Last failed attempt recorded |

### Indicators of Compromise (IOCs)

- **Source IP:** 192.168.65.1 (attacker machine on internal network)
- **Target service:** SSH (port 22)
- **Username attempted:** `fakeuser` (non-existent account)
- **Volume:** 20 attempts in 46 seconds (~0.43 attempts/second)

## Response Recommendation

### Immediate Containment
- Block the source IP at the host firewall: `sudo ufw deny from 192.168.65.1`
- Temporarily disable password-based SSH authentication if not required

### Remediation
- Implement `fail2ban` to automatically block IPs after N failed attempts
- Configure SSH to use key-based authentication only (`PasswordAuthentication no` in `/etc/ssh/sshd_config`)
- Restrict SSH access to specific IP ranges or use a VPN

### Prevention
- Deploy SSH rate limiting at the network level
- Use non-standard SSH ports to reduce automated scanning
- Enable Wazuh active response to auto-block brute force sources
- Monitor for credential stuffing using leaked credential databases

## Lessons Learned

- **Wazuh's built-in rules (5712) already detect brute force**, but the custom rule (100001) adds explicit MITRE ATT&CK mapping which is valuable for reporting and framework compliance.
- **Log volume from a simple brute force is significant** — 88 events from just 20 attempts. In production, tuning alert thresholds is critical to avoid alert fatigue while maintaining detection.
- **The gap between detection and response matters** — without active response or fail2ban, an attacker could continue attempting logins indefinitely. Detection without automated response is incomplete.
