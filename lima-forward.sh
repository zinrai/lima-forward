#!/usr/bin/env bash
#
# lima-forward.sh - SSH port forwarding wrapper for Lima instances
#
# Usage: lima-forward.sh [ssh_options] INSTANCE_NAME
#
# Example:
#   lima-forward.sh -L 8080:127.0.0.1:80 debian
#   lima-forward.sh -L 8080:127.0.0.1:80 -R 9000:localhost:9000 ubuntu
#   lima-forward.sh -D 1080 -v debian

set -euo pipefail

usage() {
  cat << 'EOF'
Usage: lima-forward.sh [ssh_options] INSTANCE_NAME

A wrapper for SSH port forwarding to Lima instances.

Arguments:
  INSTANCE_NAME    Name of the Lima instance (e.g., default, debian)
  ssh_options      Any SSH options (-L, -R, -D, -v, -o, etc.)

Examples:
  # Local port forwarding
  lima-forward.sh -L 8080:127.0.0.1:80 debian

  # Multiple port forwards
  lima-forward.sh -L 8080:127.0.0.1:80 -R 9000:localhost:9000 ubuntu

  # Dynamic port forwarding (SOCKS proxy)
  lima-forward.sh -D 1080 debian

  # With verbose output
  lima-forward.sh -L 8080:127.0.0.1:80 -v debian

  # With custom SSH options
  lima-forward.sh -L 8080:127.0.0.1:80 -o ServerAliveInterval=60 debian

EOF
  exit 1
}

if [ "$#" -eq 0 ]; then
  usage
fi

case "$1" in
  -h|--help)
    usage
    ;;
esac

# Extract the last argument as INSTANCE_NAME
INSTANCE_NAME="${!#}"

# Build SSH options array (all arguments except the last one)
SSH_OPTIONS=()
while [ "$#" -gt 1 ]; do
  SSH_OPTIONS+=("$1")
  shift
done

SSH_CONFIG_FILE="$HOME/.lima/${INSTANCE_NAME}/ssh.config"
LIMA_HOSTNAME="lima-${INSTANCE_NAME}"

if [ ! -f "$SSH_CONFIG_FILE" ]; then
  echo "Error: SSH config file not found: $SSH_CONFIG_FILE" >&2
  echo "Hint: Run 'limactl list' to see available instances" >&2
  exit 1
fi

SSH_CMD=(ssh -F "$SSH_CONFIG_FILE" -N -S none "${SSH_OPTIONS[@]}" "$LIMA_HOSTNAME")

echo "Executing: ${SSH_CMD[*]}"
echo "Press Ctrl+C to stop..."
echo ""

exec "${SSH_CMD[@]}"
