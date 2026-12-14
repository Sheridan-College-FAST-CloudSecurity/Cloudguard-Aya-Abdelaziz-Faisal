#!/bin/bash
# =====================================================
# firewall.sh - CloudGuard host firewall (iptables)
# Least privilege: allow only the needed traffic,
# log and drop everything else.
# Run as root AFTER the CloudGuard containers are started.
# Usage: sudo ./firewall.sh [VPC_CIDR]
# =====================================================

# ---------- Settings ----------
VPC_CIDR="${1:-10.0.0.0/16}"   # VPC range (bastion and ALB are inside it)
IMDS="169.254.169.254"         # AWS instance metadata service

# Read the network of the gateway and the IP of the scanner from Docker
FRONTEND_NET=$(docker network inspect cloudguard_frontend -f '{{(index .IPAM.Config 0).Subnet}}')
SCANNER_IP=$(docker inspect scanner -f '{{(index .NetworkSettings.Networks "cloudguard_egress").IPAddress}}')

echo "===== CloudGuard Firewall ====="
echo "VPC range:       $VPC_CIDR"
echo "Gateway network: $FRONTEND_NET"
echo "Scanner IP:      $SCANNER_IP"

# Stop if the containers are not running
if [ -z "$FRONTEND_NET" ] || [ -z "$SCANNER_IP" ]; then
    echo "ERROR: start the CloudGuard containers first (docker compose up -d)."
    exit 1
fi

# ---------- Part 1: INPUT chain (traffic to the host) ----------
# 1. Local programs on the host
iptables -A INPUT -i lo -j ACCEPT
# 2. Replies to connections the host started (updates, ECR)
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
# 3. SSH only from inside the VPC (the bastion)
iptables -A INPUT -p tcp --dport 22 -s "$VPC_CIDR" -j ACCEPT
# 4. Log what is dropped
iptables -A INPUT -j LOG --log-prefix "FW-INPUT-DROP: "
# 5. Drop everything else
iptables -P INPUT DROP

# ---------- Part 2: DOCKER-USER chain (traffic of the containers) ----------
# Docker does not use INPUT for container traffic, so these rules go here
# Delete the default rule Docker puts in this chain
iptables -F DOCKER-USER

# 6. Replies of connections that are already allowed
iptables -A DOCKER-USER -m conntrack --ctstate ESTABLISHED,RELATED -j RETURN
# 7. Only the scanner can reach the instance metadata
iptables -A DOCKER-USER -s "$SCANNER_IP" -d "$IMDS" -p tcp --dport 80 -j RETURN
iptables -A DOCKER-USER -d "$IMDS" -j LOG --log-prefix "FW-IMDS-BLOCK: "
iptables -A DOCKER-USER -d "$IMDS" -j DROP
# 8. Gateway: only port 8080 from inside the VPC (the ALB)
iptables -A DOCKER-USER -d "$FRONTEND_NET" -p tcp --dport 8080 -s "$VPC_CIDR" -j RETURN
iptables -A DOCKER-USER -d "$FRONTEND_NET" -j LOG --log-prefix "FW-GW-IN-BLOCK: "
iptables -A DOCKER-USER -d "$FRONTEND_NET" -j DROP
# 9. Gateway cannot go to the internet
iptables -A DOCKER-USER -s "$FRONTEND_NET" -j LOG --log-prefix "FW-GW-OUT-BLOCK: "
iptables -A DOCKER-USER -s "$FRONTEND_NET" -j DROP

# ---------- Show the result ----------
echo "----- INPUT -----"
iptables -L INPUT -v -n --line-numbers
echo "----- DOCKER-USER -----"
iptables -L DOCKER-USER -v -n --line-numbers
echo "===== Firewall applied ====="
