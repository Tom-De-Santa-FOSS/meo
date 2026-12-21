# shellcheck shell=bash
# Shared settings, sourced by every script. Each value can be set in the environment or in
# ./meo.env (copy meo.env.example). Defaults keep all work under /var/tmp/meo, so the paths the
# seats see and might write down hold no user name.
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck disable=SC1091
[ -f "$HERE/meo.env" ] && . "$HERE/meo.env"
MEO_HOME=${MEO_HOME:-/var/tmp/meo}
MEO_KIT=${MEO_KIT:-$MEO_HOME/kit}
MEO_KIT_URL=${MEO_KIT_URL:-https://github.com/band-ai/starfield-buildathon-2026}
MEO_RUN=${MEO_RUN:-$MEO_HOME/run}
MEO_PROFILE=${MEO_PROFILE:-$HOME/.claude-meo}
MEO_TRANSPORT=${MEO_TRANSPORT:-claude-code-cli}
MEO_DISPATCH=${MEO_DISPATCH:-$HERE/factory/dispatch}
MEO_BIN=${MEO_BIN:-$HOME/.local/bin}
BAND_APP=${BAND_APP:-$(command -v band-desktop || echo "$HOME/AppImages/band.appimage")}
BAND_LD_PRELOAD=${BAND_LD_PRELOAD:-}
# shellcheck disable=SC2034  # used by the scripts that source this file
SEATS="planner builder checker tuner designer critic"
R=$MEO_RUN/result

# The Band handle that owns the seats, e.g. "alice1234". Read from the signed-in account.
owner() {
  [ -n "${MEO_OWNER:-}" ] && { echo "$MEO_OWNER"; return; }
  band whoami --json | python3 -c 'import json,sys; print(json.load(sys.stdin)["handle"])'
}

# A header line of a seat's mandate, e.g. `field Model planner`.
field() { sed -n "s/^$1: //p" "$HERE/factory/mandates/$2.md" | head -1; }

# The model seat $1 runs on: MEO_MODEL_<SEAT>, else MEO_MODEL, else (Claude Code only) its mandate's
# Model: line. Fails on other runtimes when neither is set: the mandates name Claude models.
seat_model() {
  local v="MEO_MODEL_${1^^}"
  if [ -n "${!v:-}" ]; then echo "${!v}"
  elif [ -n "${MEO_MODEL:-}" ]; then echo "$MEO_MODEL"
  elif [ "$MEO_TRANSPORT" = claude-code-cli ]; then field Model "$1"
  else echo "Set MEO_MODEL (or $v) to a model for $MEO_TRANSPORT, e.g. provider/model: the mandates name Claude models." >&2; return 1
  fi
}

# The effort seat $1 runs at: its mandate's Effort: line on Claude Code, else empty (the runtime's default).
seat_effort() { if [ "$MEO_TRANSPORT" = claude-code-cli ]; then field Effort "$1"; fi; }

# The command the seats' runtime needs on PATH.
runtime_cmd() { case $MEO_TRANSPORT in claude-code-cli) echo claude ;; opencode) echo opencode ;; esac; }

# The kickoff text for stage $1, with this machine's paths filled in.
kickoff() {
  sed -e "s|{KIT}|$MEO_KIT|g" -e "s|{RESULT}|$R|g" -e "s|{CHECKS}|$MEO_RUN/checks|g" "$MEO_DISPATCH/stage-$1.txt"
}

# The participant id of the planner seat in room $1, for --mention. $2 is the owner handle.
planner_id() {
  band chat participants "$1" --json --as "$2/planner" \
    | python3 -c 'import json,sys; print(next(p["id"] for p in json.load(sys.stdin) if p["handle"].endswith("/planner")))'
}
