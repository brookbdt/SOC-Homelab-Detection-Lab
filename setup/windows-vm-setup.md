# Windows VM Setup Guide

## Prerequisites

- UTM installed on macOS (`brew install --cask utm`)
- Windows 11 ARM64 ISO from Microsoft

## VM Creation

1. Open UTM → Create New VM → **Virtualize** → **Windows**
2. Check **"Install Windows 10 or higher"**
3. Select your Windows 11 ARM64 ISO
4. Configuration: RAM 4 GB, CPU 2 cores, Storage 40 GB
5. Network: Shared Network (required for communication with Docker host)
6. Name: `Windows 11 - SOC Endpoint`

## Windows Installation

1. Boot the VM, press any key to boot from ISO
2. Select Windows 11 Pro (provides more security logging options)
3. Skip product key ("I don't have a product key")
4. Use offline account to bypass Microsoft account requirement
5. Complete setup

## Install SPICE Guest Tools

Download from inside the VM: `https://mac.getutm.app/support/`

This provides clipboard sharing, better display resolution, and improved networking.

## Install Sysmon

Sysmon provides the rich endpoint telemetry that makes detection engineering possible.

1. Download Sysmon: `https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon`
2. Download SwiftOnSecurity config: `https://github.com/SwiftOnSecurity/sysmon-config`
3. Install in PowerShell (Admin):

```powershell
.\Sysmon64.exe -accepteula -i sysmonconfig-export.xml
```

## Install Wazuh Agent

1. Open Wazuh Dashboard → Agents → Deploy new agent
2. Select Windows, enter manager IP: `192.168.65.1`
3. Copy and run the generated PowerShell command (as Admin)
4. Start the agent: `net start wazuh`

## Configure Sysmon Log Forwarding

Edit `C:\Program Files (x86)\ossec-agent\ossec.conf` and add inside the `<ossec_config>` block:

```xml
<localfile>
  <location>Microsoft-Windows-Sysmon/Operational</location>
  <log_format>eventchannel</log_format>
</localfile>
```

Restart the agent:

```powershell
net stop wazuh
net start wazuh
```

## Verification

- Wazuh Dashboard → Agents: Windows agent should show as "Active"
- Wazuh Dashboard → Events: Sysmon events (Event IDs 1, 3, 11, 13) should appear
