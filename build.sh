#!/usr/bin/env bash
# Build and install script for the Hyprland rice.
# Forwards to install.sh.

set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$REPO/install.sh" "$@"
