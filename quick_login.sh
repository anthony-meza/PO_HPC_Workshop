#!/bin/bash
# quick_login.sh: stops ssh from asking for your password at every login.
#
# Run it on your Mac or Linux laptop, not on the servers.
# It does not work on Windows. Windows users: see the SSH key link in resources.md.
#
# Usage:
#   bash quick_login.sh your.username
#
# Steps:
#   1. Creates an SSH key at ~/.ssh/id_rsa, unless one exists.
#      The key has no passphrase. Anyone using your laptop account can log in as you.
#   2. Copies the key to each server listed below. Type your password once per
#      server. ssh stops asking for it after that.

# ---- Read your username ---------------------------------------------------------
if [ -z "$1" ]; then
    echo "Usage: bash quick_login.sh your.username" >&2
    exit 1
fi
username=$1

# ---- Servers to set up ----------------------------------------------------------
# Remove any you do not use, or add others.
servers=(
    "hydra.whoi.edu"
    "ilko.whoi.edu"
)

# ---- Step 1: create the SSH key ---------------------------------------------------
# 4096-bit RSA key, labelled with your username, with no passphrase.
if [ ! -f ~/.ssh/id_rsa ]; then
    echo "Generating SSH key..."
    ssh-keygen -t rsa -b 4096 -C "$username" -N "" -f ~/.ssh/id_rsa
else
    echo "SSH key already exists. Skipping key generation."
fi

# ---- Step 2: copy the key to each server ------------------------------------------
# ssh-copy-id asks for your password once per server.
for server in "${servers[@]}"; do
    echo "Copying SSH key to $server..."
    ssh-copy-id "$username@$server"
done

echo "SSH key setup complete for all servers."
