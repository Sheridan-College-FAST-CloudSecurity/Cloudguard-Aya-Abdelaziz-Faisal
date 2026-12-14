#!/bin/bash

# Stop the script if a command fails
set -e

# Configure SSH to allow key-based authentication only
cat > /etc/ssh/sshd_config.d/00-cloudguard.conf <<'EOF'
PasswordAuthentication no
PubkeyAuthentication yes
KbdInteractiveAuthentication no
EOF

# sshd -t needs this folder; at first boot it does not exist yet
mkdir -p /run/sshd

# Validate the SSH configuration before restarting
sshd -t

# Restart SSH to apply the security settings
systemctl restart ssh

# Remove unnecessary packages to reduce the attack surface
apt remove -y ftp inetutils-telnet modemmanager

# Install automatic security updates without interactive prompts
DEBIAN_FRONTEND=noninteractive apt install -y unattended-upgrades

# Enable daily package updates and unattended upgrades
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF

# Enable and start the automatic upgrade service
systemctl enable --now unattended-upgrades

# Enable the automatic update timers
systemctl enable --now apt-daily.timer apt-daily-upgrade.timer

# Display the effective SSH authentication settings
sshd -T | grep -E '^(passwordauthentication|pubkeyauthentication|kbdinteractiveauthentication) '

# Display the automatic update configuration
cat /etc/apt/apt.conf.d/20auto-upgrades

# Display the completion message
echo "CloudGuard host hardening completed."
