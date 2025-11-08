#!/usr/bin/env bash
set -euo pipefail
if [ -z "${1:-}" ]; then
  echo "Usage: scripts/new_app.sh <name> [--pg]" >&2
  exit 1
fi
NAME="$1"
PG="${2:-}"
if [ "$PG" = "--pg" ]; then
  make new-pg NAME="$NAME"
else
  make new NAME="$NAME"
fi
