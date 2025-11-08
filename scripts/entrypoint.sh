#!/usr/bin/env bash
set -e
# Simple entrypoint that prints helpful tips the first time
if [ -z "${QUIET}" ]; then
  echo "Rails Repro Container ready."
  echo "Workspace mounted at /workspace (host project dir)."
  echo "Bundler cache at /bundle."
  echo "You can run rails commands like: rails -v"
fi
exec "$@"
