#!/bin/bash
# Sends a stage kickoff into the existing room when ./run.sh got as far as the room but the send
# failed. Usage: ./resend.sh <stage 1-4>. Look in the room first: send only if nothing arrived.
# Sends at most once per stage.
set -euo pipefail
. "$(dirname "$0")/config.sh"
N=${1:?stage number 1-4}
J=$MEO_RUN
[ -s "$J/room" ] || { echo "NOT SENT: no room yet ($J/room). Use ./run.sh 1."; exit 1; }
[ -f "$J/stage-$N.sent" ] && { echo "NOT SENT: the stage $N kickoff was already sent."; exit 1; }
[ -f "$MEO_DISPATCH/stage-$N.txt" ] || { echo "NOT SENT: $MEO_DISPATCH/stage-$N.txt is missing."; exit 1; }
C=$(cat "$J/room")
O=$(owner)
PLANNER=$(planner_id "$C" "$O") || { echo "NOT SENT: could not find the planner in room $C."; exit 1; }
date -u +%FT%TZ > "$J/stage-$N.start"
if band room send "$C" "$(kickoff "$N")" --mention "$PLANNER"; then
  touch "$J/stage-$N.sent"
  echo "Stage $N kickoff sent in room $C. Leave Band alone until the seats finish."
else
  echo "NOT SENT. Do not repeat; read the error above."
  exit 1
fi
