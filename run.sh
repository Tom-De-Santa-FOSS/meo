#!/bin/bash
# Sends one stage kickoff. Usage: ./run.sh <stage 1-4>
# Run it in your own terminal, after ./band.sh, and leave the machine alone until the stage is final.
# One room for all four stages: stage 1 configures the seats and creates the room, stages 2-4 send
# into it. Each stage is sent at most once: a second kickoff would be a person steering the seats.
# MEO_KEEP_REPO=1 lets stage 1 start on a repository that already holds code (rehearsals only).
set -euo pipefail
. "$(dirname "$0")/config.sh"
N=${1:?stage number 1-4}
case $N in 1|2|3|4) ;; *) echo "stage must be 1-4"; exit 1;; esac
J=$MEO_RUN
stop() { echo; echo "NOT SENT: $*"; exit 1; }

# --- checks before anything is touched ---
[ -f "$J/stage-$N.sent" ] && stop "stage $N was already sent. Never send a second kickoff."
[ -f "$J/stage-$N.start" ] && stop "stage $N was already attempted ($(cat "$J/stage-$N.start")). A send may have gone through: look in the room, then use ./resend.sh $N only if nothing arrived."
[ -f "$MEO_DISPATCH/stage-$N.txt" ] || stop "$MEO_DISPATCH/stage-$N.txt is missing."
if [ "$N" = 1 ]; then
  [ -f "$J/room" ] && stop "stage 1 already has a room ($(cat "$J/room")). Never create a second room."
else
  [ -s "$J/room" ] || stop "$J/room is missing: stage 1 has not created the room."
fi
[ -d "$R/.git" ] || stop "$R is not a git repository. Run ./install.sh."
command -v "$(runtime_cmd)" >/dev/null || stop "the $MEO_TRANSPORT runtime ($(runtime_cmd)) is missing."
command -v factory-python >/dev/null || stop "factory-python is missing. Run ./install.sh."
[ -d "$MEO_KIT/harness" ] || stop "the event kit is missing at $MEO_KIT. Run ./install.sh."
for a in $SEATS; do seat_model "$a" >/dev/null || stop "no model for $a."; done
if [ "$MEO_TRANSPORT" = claude-code-cli ]; then
  [ -f "$MEO_PROFILE/.credentials.json" ] || stop "the clean profile is not signed in."
  tr '\0' '\n' < "/proc/$(pgrep -x jamd | head -1)/environ" 2>/dev/null | grep "^CLAUDE_CONFIG_DIR=$MEO_PROFILE$" >/dev/null \
    || stop "Band is not on the clean profile. Run ./band.sh first."
  [ -n "$(find "$MEO_PROFILE/projects" -name '*.jsonl' -mmin -2 2>/dev/null | head -1)" ] && stop "a seat was active in the last 2 minutes. Wait until they are quiet."
fi
if [ "$N" = 1 ]; then
  [ -n "${MEO_KEEP_REPO:-}" ] || [ -z "$(find "$R" -mindepth 1 -maxdepth 1 ! -name .git)" ] || stop "$R is not empty; stage 1 must start from nothing."
else
  P=$((N-1))
  [ -f "$R/stage-$P/Dockerfile" ] || stop "stage-$P/ is not there yet."
  [ -z "$(git -C "$R" status --porcelain --untracked-files=no)" ] || stop "$R has uncommitted changes; stage $P may not be finished."
  git -C "$R" log --format=%s | grep -i "stage $P final" >/dev/null \
    || { read -rp "No 'Stage $P final' commit found. Send anyway? [y/N] " a; [ "$a" = y ] || stop "stage $P is not final."; }
fi
for i in $(seq 1 30); do band list >/dev/null 2>&1 && break; sleep 2; [ "$i" = 30 ] && stop "Band is not answering. Wait a minute and run this again."; done
O=$(owner)

read -rp "Send the stage $N kickoff now? This cannot be repeated. [y/N] " a; [ "$a" = y ] || stop "you said no."

# --- keep the machine awake for 5 hours, where systemd is there ---
command -v systemd-inhibit >/dev/null && setsid nohup systemd-inhibit --what=idle:sleep:shutdown --mode=block --why="Meo stage $N" sleep 18000 >/dev/null 2>&1 &

# --- stage 1 only: give each seat its mandate, model, effort and the skills it may load ---
# A seat reads its mandate when its room session starts, so after stage 1 the mandates are frozen.
# Claude Code reads skills from the seats' profile; opencode finds them in .opencode/skills above its folder.
if [ "$N" = 1 ]; then
  if [ "$MEO_TRANSPORT" = claude-code-cli ]; then
    SK=$MEO_PROFILE/skills
    cp "$HERE/factory/mandates/seat-settings.json" "$MEO_PROFILE/settings.json"
  else
    SK=$MEO_HOME/.opencode/skills
  fi
  mkdir -p "$SK"
  for s in "$HERE"/factory/mandates/skills/*/; do rm -rf "${SK:?}/$(basename "$s")"; cp -R "$s" "$SK/"; done
  for a in $SEATS; do
    band agent instructions set --as "$O/$a" --instructions-file "$HERE/factory/mandates/$a.md" >/dev/null \
      || stop "could not set $a's instructions. Run this again."
    band runtime template set --as "$O/$a" --spawn-cwd "$R" --runtime-model "$(seat_model "$a")" --runtime-effort "$(seat_effort "$a")" \
      --git-author-name "$a" --git-author-email "$a@factory.invalid" --apply-and-restart >/dev/null \
      || stop "could not configure $a. Run this again."
  done
  sleep 8
fi
band list
[ "$(band list | grep -cE "^$O/(${SEATS// /|}) .*Connected")" = 6 ] || stop "not all six seats are Connected. Run this again in a minute."

# --- one room for all stages ---
if [ "$N" = 1 ]; then
  C=$(band chat new --as "$O/planner" --with "$O/builder" --with "$O/checker" --with "$O/tuner" --with "$O/designer" --with "$O/critic" \
    | grep -oE '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}' | head -1)
  [ -n "$C" ] || stop "could not create the room. Run this again."
  echo "$C" > "$J/room"   # from here on a stage 1 rerun is refused
  ME=$(band whoami --json | python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])')
  band chat add "$C" "$ME" --as "$O/planner" >/dev/null || true
else
  C=$(cat "$J/room")
fi
PLANNER=$(planner_id "$C" "$O") || stop "could not find the planner in room $C. Run this again."
MSG=$(kickoff "$N")
date -u +%FT%TZ > "$J/stage-$N.start"   # from here on a rerun of this stage is refused
sleep 10   # Band refuses a send while it is still adding members
ok=0
for _ in 1 2 3 4; do
  if out=$(band room send "$C" "$MSG" --mention "$PLANNER" 2>&1); then ok=1; break; fi
  echo "$out"
  # only a refusal is safe to repeat: a refused message is never stored
  echo "$out" | grep "membership is changing" >/dev/null || break
  sleep 10
done
if [ $ok = 1 ]; then
  touch "$J/stage-$N.sent"
  echo; echo "Stage $N kickoff sent in room $C at $(cat "$J/stage-$N.start")."
  echo "Leave Band and the result repository alone until the planner commits 'Stage $N final'."
else
  echo; echo "THE SEND FAILED. Do not run this again: check the room, then use ./resend.sh $N if nothing arrived."
  exit 1
fi
