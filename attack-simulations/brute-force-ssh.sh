#!/bin/bash
# SSH Brute Force Simulation
# MITRE ATT&CK: T1110 — Brute Force
#
# Purpose: Simulate a brute force SSH attack by attempting multiple
# logins with invalid credentials against a target host.
#
# Prerequisites: sshpass (brew install hudochenkov/sshpass/sshpass)
#
# Usage: ./brute-force-ssh.sh <TARGET_IP>

TARGET_IP="${1:-192.168.65.6}"
FAKE_USER="fakeuser"
FAKE_PASS="wrongpassword"
ATTEMPTS=20

echo "[*] Starting SSH brute force simulation against $TARGET_IP"
echo "[*] User: $FAKE_USER | Attempts: $ATTEMPTS"
echo "[*] MITRE ATT&CK: T1110 — Brute Force"
echo ""

for i in $(seq 1 $ATTEMPTS); do
    echo "[attempt $i/$ATTEMPTS] Trying $FAKE_USER@$TARGET_IP..."
    sshpass -p "$FAKE_PASS" ssh -o StrictHostKeyChecking=no -o ConnectTimeout=3 "$FAKE_USER@$TARGET_IP" 2>/dev/null
done

echo ""
echo "[*] Simulation complete. Check Wazuh dashboard for:"
echo "    - Rule 5710: Attempt to login using non-existent user"
echo "    - Rule 5551: Multiple failed logins in small period"
echo "    - Rule 5712: Brute force trying to get access"
echo "    - Rule 100001: Custom SSH Brute Force detection"
