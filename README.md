# SOC Homelab Detection Lab

A fully functional Security Operations Center homelab built to demonstrate detection engineering, log analysis, and incident response capabilities using open-source tools.

## Why I Built This

To develop and demonstrate practical SOC analyst and detection engineering skills — not just tool installation, but the ability to detect real attack techniques, write custom detection rules mapped to MITRE ATT&CK, and produce incident response documentation.

## Architecture

![Lab Architecture](screenshots/architecture-diagram.png)

**Components:**
- **Wazuh SIEM 4.9.2** — Deployed via Docker (manager, indexer, dashboard) for centralized log collection, correlation, and alerting
- **Windows 11 ARM VM** — Monitored endpoint with Sysmon for rich process/registry/network telemetry
- **Ubuntu 24.04 Server VM** — Monitored endpoint with auditd for system call logging
- **Wazuh Agents** — Installed on both VMs, forwarding logs to the SIEM in real time

## Attacks Simulated

| # | Attack | MITRE ATT&CK | Target | Detection Method |
|---|--------|-------------|--------|-----------------|
| 1 | SSH Brute Force | T1110 — Brute Force | Ubuntu | Failed auth log correlation |
| 2 | Windows Reconnaissance | T1082, T1016 — System/Network Discovery | Windows | Sysmon process creation (Event ID 1) |
| 3 | Scheduled Task Persistence | T1053.005 — Scheduled Task | Windows | Sysmon command line monitoring |
| 4 | Registry Run Key Persistence | T1547.001 — Registry Run Keys | Windows | Sysmon registry modification (Event ID 13) |

### Persistence Simulation on Windows

Scheduled task creation (`schtasks`), registry run key modification (`reg add`), and cleanup — all captured by Sysmon and forwarded to Wazuh:

![Persistence Simulation on Windows](screenshots/persistence-simulation-windows.png)

## Detection Evidence

### SSH Brute Force Detection (Ubuntu)

Wazuh dashboard showing custom rule 100001 firing after multiple failed SSH login attempts, alongside correlated `sshd` and PAM events:

![SSH Brute Force Detection](screenshots/wazuh-ssh-bruteforce-detection.png)

### Windows Attack Detections

All three Windows custom rules triggering in sequence — reconnaissance commands (100002), scheduled task persistence (100003), and registry run key modification (100004):

![Windows Attack Detections](screenshots/wazuh-windows-detections.png)

## Custom Detection Rules

All rules are in [`detection-rules/local_rules.xml`](detection-rules/local_rules.xml) and mapped to MITRE ATT&CK:

| Rule ID | Description | MITRE ID | Level |
|---------|-------------|----------|-------|
| 100001 | SSH Brute Force — multiple failed logins in 120s | T1110 | 10 |
| 100002 | Windows Reconnaissance Commands Detected | T1082, T1016 | 8 |
| 100003 | Scheduled Task Created — Potential Persistence | T1053.005 | 10 |
| 100004 | Registry Run Key Modified — Potential Persistence | T1547.001 | 10 |

## Incident Reports

Each simulated attack has a corresponding incident response report documenting detection, investigation, and response recommendations:

1. [SSH Brute Force Attack](incident-reports/01-ssh-brute-force.md)
2. [Windows Reconnaissance](incident-reports/02-windows-reconnaissance.md)
3. [Persistence via Registry Run Keys](incident-reports/03-persistence-registry-runkey.md)

## What I Learned

1. **Detection engineering is about understanding attacker behavior, not just writing regex.** Mapping rules to MITRE ATT&CK forces you to think about why an attacker does something, not just what they type.

2. **Telemetry quality determines detection quality.** Without Sysmon, Windows provides limited visibility. The difference between default Windows event logs and Sysmon-enriched telemetry is the difference between guessing and knowing.

3. **False positives are a real challenge.** Commands like `whoami` and `systeminfo` are used legitimately by admins. Writing rules that catch attackers without drowning analysts in noise requires baselining and tuning.

## Repository Structure

```
soc-homelab-detection-lab/
├── README.md
├── architecture/
│   └── lab-diagram.png
├── detection-rules/
│   └── local_rules.xml
├── attack-simulations/
│   ├── brute-force-ssh.sh
│   ├── windows-recon.ps1
│   └── persistence-simulation.ps1
├── incident-reports/
│   ├── 01-ssh-brute-force.md
│   ├── 02-windows-reconnaissance.md
│   └── 03-persistence-registry-runkey.md
├── setup/
│   ├── wazuh-docker-setup.md
│   ├── windows-vm-setup.md
│   └── ubuntu-vm-setup.md
└── screenshots/
```

## Setup Instructions

See the [setup/](setup/) directory for step-by-step deployment guides:

1. [Wazuh Docker Deployment](setup/wazuh-docker-setup.md)
2. [Windows VM + Sysmon Setup](setup/windows-vm-setup.md)
3. [Ubuntu VM + auditd Setup](setup/ubuntu-vm-setup.md)

## Tools Used

- **Wazuh 4.9.2** — Open-source SIEM/XDR
- **Sysmon** — Windows endpoint telemetry (SwiftOnSecurity config)
- **auditd** — Linux audit framework
- **Docker** — Container deployment for Wazuh stack
- **UTM** — macOS virtualization (Apple Silicon native)
- **MITRE ATT&CK** — Detection rule mapping framework
