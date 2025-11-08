#!/usr/bin/env bash
set -euo pipefail
if [ -z "${1:-}" ]; then
  echo "Usage: scripts/server.sh <name>" >&2
  exit 1
fi
NAME="$1"
make server NAME="$NAME"
