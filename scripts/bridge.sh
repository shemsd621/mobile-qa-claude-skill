#!/usr/bin/env bash
# Send one request line to the Windows QA bridge and print its result.
#
# Usage:   bridge.sh "<cmd>[; <cmd> ...]" [timeout_in_half_seconds]
# Example: bridge.sh "tap 540 1200; wait 2000; shot s010_home; ui s010_home"
#
# The bridge ("Start QA bridge.vbs") watches req.txt in the evidence folder and
# writes the result to done.txt. Override the folder with QA_EVIDENCE_DIR.
set -euo pipefail

if [[ $# -lt 1 || -z "$1" ]]; then
  echo "Usage: $(basename "$0") \"<cmd>[; <cmd> ...]\" [timeout_in_half_seconds]" >&2
  exit 2
fi

EVIDENCE_DIR="${QA_EVIDENCE_DIR:-$HOME/mnt/Downloads/qa-evidence}"
TIMEOUT_STEPS="${2:-90}"   # 90 x 0.5 s = 45 s
REQUEST_ID="$(date +%s%N)"

if [[ ! -d "$EVIDENCE_DIR" ]]; then
  echo "Evidence folder not found: $EVIDENCE_DIR (set QA_EVIDENCE_DIR)" >&2
  exit 1
fi

# Write to a temp file first, then rename, so the bridge never reads a partial request.
printf '%s\n%s\n' "#$REQUEST_ID" "$1" > "$EVIDENCE_DIR/req.tmp"
mv -f "$EVIDENCE_DIR/req.tmp" "$EVIDENCE_DIR/req.txt"

for ((i = 0; i < TIMEOUT_STEPS; i++)); do
  sleep 0.5
  if grep -q "#$REQUEST_ID" "$EVIDENCE_DIR/done.txt" 2>/dev/null; then
    grep -v '^#' "$EVIDENCE_DIR/done.txt"
    exit 0
  fi
done

echo "TIMEOUT (is the bridge running?)" >&2
exit 1
