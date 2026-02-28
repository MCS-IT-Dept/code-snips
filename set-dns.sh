#!/bin/bash

# Set DNS manually to Cloudflare 1.1.1.3 on Ubuntu Server LTS 24.04+
# Before running, remember to make it executable --> i.e., 
# chmod +x set-dns.sh
# sudo ./set-dns.sh

# Exit on error
set -e

DNS_SERVER="1.1.1.3"

# Find default network interface
INTERFACE=$(ip route | awk '/default/ {print $5}')

if [ -z "$INTERFACE" ]; then
    echo "No active network interface found."
    exit 1
fi

echo "Detected interface: $INTERFACE"

# Find netplan file
NETPLAN_FILE=$(ls /etc/netplan/*.yaml | head -n 1)

if [ -z "$NETPLAN_FILE" ]; then
    echo "No netplan configuration file found."
    exit 1
fi

echo "Using netplan file: $NETPLAN_FILE"

# Backup existing configuration
sudo cp "$NETPLAN_FILE" "${NETPLAN_FILE}.bak"

echo "Backup created at ${NETPLAN_FILE}.bak"

# Add or replace nameserver section
sudo sed -i "/ethernets:/a\    $INTERFACE:\n      nameservers:\n        addresses: [$DNS_SERVER]" "$NETPLAN_FILE"

echo "Applying netplan configuration..."
sudo netplan apply

echo "DNS set to $DNS_SERVER"
