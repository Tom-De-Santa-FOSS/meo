#!/bin/bash
# Restarts Band Desktop so its agents run on the empty Claude Code profile $MEO_PROFILE.
# Anything in a personal profile (instructions, skills, tools) would reach every seat.
# With MEO_TRANSPORT=opencode it only restarts Band, so the daemon sees factory-python on PATH.
# Linux only (.deb/.rpm package or AppImage). Run it in your own terminal after signing that profile in once:
#   CLAUDE_CONFIG_DIR=$MEO_PROFILE claude     (then /login, then /exit)
set -euo pipefail
. "$(dirname "$0")/config.sh"
P=$MEO_PROFILE
C=; [ "$MEO_TRANSPORT" = claude-code-cli ] && C=1   # Claude Code only: the clean profile
[ -z "$C" ] || [ -f "$P/.credentials.json" ] || { echo "Sign in first: CLAUDE_CONFIG_DIR=$P claude  (then /login)"; exit 1; }
[ -x "$BAND_APP" ] || { echo "Band Desktop not found at $BAND_APP. Set BAND_APP to the band-desktop program or the AppImage."; exit 1; }
command -v factory-python >/dev/null || { echo "factory-python is not on PATH. Run ./install.sh, then add $MEO_BIN to PATH."; exit 1; }
mkdir -p "$MEO_HOME"
app=$(basename "$BAND_APP")
pkill -f "$app" || true
sleep 2
pkill -x jamd || true
pkill -f -- "--permission-prompt-tool mcp__jam__" || true
sleep 3
while pgrep -f "$app|/tmp/.mount_band" >/dev/null || pgrep -x jamd >/dev/null; do sleep 1; done
sleep 2
args=()
while IFS='=' read -r name _; do
  case $name in CLAUDE_*|JAM_*) args+=(-u "$name") ;; esac
done < <(env)
[ -n "$C" ] && args+=(CLAUDE_CONFIG_DIR="$P" CLAUDE_CODE_DISABLE_BACKGROUND_TASKS=1)
args+=(DESKTOPINTEGRATION=1)
[ -n "$BAND_LD_PRELOAD" ] && args+=(LD_PRELOAD="$BAND_LD_PRELOAD")
setsid env "${args[@]}" "$BAND_APP" >"$MEO_HOME/band-app.log" 2>&1 &
for i in $(seq 1 45); do
  band daemon status 2>/dev/null | grep 'daemon running' >/dev/null && break
  sleep 2
  [ "$i" = 45 ] && { echo "Band did not start in 90 seconds. Run this script again."; exit 1; }
done
sleep 5
band list
[ -n "$C" ] || { echo "Band is running."; exit 0; }
d=$(pgrep -x jamd | head -1)
tr "\0" "\n" < "/proc/$d/environ" | grep "^CLAUDE_CONFIG_DIR=$P$" >/dev/null || { echo "WARNING: the Band daemon is not on the clean profile."; exit 1; }
echo "Band is running on the clean profile."
