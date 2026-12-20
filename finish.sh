#!/bin/bash
# After stage 4 is final and the room log is saved as room.json in the result repository:
# copies the factory files and a usage report into it, then runs the event's checks.
# Commits nothing: you review and commit.
set -euo pipefail
. "$(dirname "$0")/config.sh"
OUT=$MEO_RUN/checks/final-$(date +%H%M%S)
[ -f "$R/room.json" ] || ls "$R"/room-*.json >/dev/null 2>&1 || echo "MISSING: $R/room.json (download the room from Band)"
rm -rf "$R/mandates" && cp -R "$HERE/factory/mandates" "$R/mandates"
cp "$HERE/factory/README.md" "$HERE/factory/FACTORY.md" "$R/"
cd "$MEO_KIT"
factory-python -m harness usage "$R" --home "$MEO_PROFILE" --out "$R/usage.json" | tail -2
echo "--- offline check"
factory-python -m harness check "$R" --track exposure || true
echo "--- personal paths and handles in the repository (should be none outside room logs)"
O=$(owner 2>/dev/null || true)
grep -rIl --exclude-dir=.git --exclude='room*.json' -e "/home/" -e "/Users/" ${O:+-e "$O"} "$R" || echo "none"
echo "--- shipped checks, all stages, graded mode (takes several minutes)"
factory-python -m harness run --track exposure --repo "$R" --all --mode isolated --out "$OUT" 2>&1 | grep -E "claims|highest|fail|pass" || true
echo "Reports: $OUT. Nothing was committed."
