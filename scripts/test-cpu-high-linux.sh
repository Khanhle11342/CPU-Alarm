#!/usr/bin/env bash
set -euo pipefail

DURATION_SECONDS="${1:-600}"
CPU_WORKERS="${2:-2}"

if command -v stress >/dev/null 2>&1; then
  stress --cpu "$CPU_WORKERS" --timeout "$DURATION_SECONDS"
  exit 0
fi

echo "stress is not installed. Starting yes workers for ${DURATION_SECONDS}s."
echo "Press Ctrl+C to stop early. Cleanup command: pkill yes"

for _ in $(seq 1 "$CPU_WORKERS"); do
  yes >/dev/null &
done

sleep "$DURATION_SECONDS"
pkill yes || true
