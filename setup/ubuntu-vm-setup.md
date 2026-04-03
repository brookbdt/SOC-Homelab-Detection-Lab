# Ubuntu Server VM Setup Guide

## Prerequisites

- UTM installed on macOS (`brew install --cask utm`)
- Ubuntu Server 24.04 ARM64 ISO: `https://ubuntu.com/download/server/arm`

## VM Creation

1. Open UTM → Create New VM → **Virtualize** → **Linux**
2. Select your Ubuntu 24.04 ARM64 ISO
3. Configuration: RAM 2 GB, CPU default, Storage 20 GB
4. Network: Shared Network
5. Name: `Ubuntu Server 24.04`

## Ubuntu Installation

1. Boot the VM and select "Try or Install Ubuntu Server"
2. Switch to serial console view if display shows "Display output is not active"
3. Choose "Continue in rich mode" for the installer
4. Configure: language, keyboard, network (DHCP), storage (use entire disk)
5. Set profile: username `brook`, server name `ubuntu-soc`
6. **Enable "Install OpenSSH server"**
7. Skip featured snaps
8. Complete installation and reboot

## Post-Installation

SSH into the VM from your Mac (more reliable than serial console):

```bash
ssh brook@192.168.65.6
```

Install auditd for system call monitoring:

```bash
sudo apt update && sudo apt install -y auditd audispd-plugins
sudo systemctl enable auditd
sudo systemctl start auditd
```

## Install Wazuh Agent

```bash
curl -s https://packages.wazuh.com/key/GPG-KEY-WAZUH | sudo gpg --no-default-keyring --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg --import && sudo chmod 644 /usr/share/keyrings/wazuh.gpg

echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" | sudo tee /etc/apt/sources.list.d/wazuh.list

sudo apt update
sudo WAZUH_MANAGER='192.168.65.1' apt install -y wazuh-agent
sudo systemctl daemon-reload
sudo systemctl enable wazuh-agent
sudo systemctl start wazuh-agent
```

## Verification

```bash
sudo systemctl status wazuh-agent
```

Agent should show as "Active" in the Wazuh Dashboard → Agents page.
