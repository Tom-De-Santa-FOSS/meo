#!/bin/bash
# shellcheck disable=SC2015  # ok and no always succeed, so A && ok || no is safe
# Reports what is installed and what is missing. Reads only: changes nothing, posts nothing.
set -uo pipefail
. "$(dirname "$0")/config.sh"
bad=0
ok() { printf '  ok       %s\n' "$1"; }
no() { printf '  MISSING  %s\n           -> %s\n' "$1" "$2"; bad=1; }

echo "Tools"
for c in git docker $(runtime_cmd) band; do command -v "$c" >/dev/null && ok "$c" || no "$c" "see INSTALL.md, Prerequisites"; done
docker info >/dev/null 2>&1 && ok "Docker daemon running" || no "Docker daemon running" "start Docker"
if command -v uv >/dev/null; then ok "uv (provides Python 3.12)"
elif python3 -c 'import sys; sys.exit(sys.version_info < (3, 12))' 2>/dev/null; then ok "python3 >= 3.12"
else no "Python 3.12+ or uv" "install uv, or Python 3.12 or newer"; fi
for a in $SEATS; do seat_model "$a" >/dev/null 2>&1 || { no "a model for every seat" "set MEO_MODEL in meo.env, see INSTALL.md, Using opencode"; break; }; done

echo "Installed by ./install.sh"
[ -d "$MEO_KIT/harness" ] && ok "event kit at $MEO_KIT" || no "event kit at $MEO_KIT" "./install.sh"
command -v factory-python >/dev/null && (cd "$MEO_KIT" 2>/dev/null && factory-python -m harness --help) >/dev/null 2>&1 \
  && ok "factory-python runs the harness" || no "factory-python on PATH" "./install.sh, and add $MEO_BIN to PATH"
[ -d "$R/.git" ] && ok "result repository at $R" || no "result repository at $R" "./install.sh"

echo "Human steps"
if [ "$MEO_TRANSPORT" = claude-code-cli ]; then
  [ -f "$MEO_PROFILE/.credentials.json" ] && ok "clean Claude Code profile signed in" \
    || no "clean Claude Code profile signed in" "you run: CLAUDE_CONFIG_DIR=$MEO_PROFILE claude   then /login, then /exit"
fi
if band daemon status 2>/dev/null | grep 'daemon running' >/dev/null; then ok "Band daemon running"
else no "Band daemon running" "you sign in to Band Desktop, then run ./band.sh"; fi
band whoami >/dev/null 2>&1 && ok "Band account signed in" || no "Band account signed in" "you sign in to Band Desktop"
if band list >/dev/null 2>&1; then
  O=$(owner 2>/dev/null)
  n=$(band list 2>/dev/null | grep -cE "^$O/(${SEATS// /|}) ")
  [ "$n" = 6 ] && ok "six seats exist" || no "six seats exist ($n of 6)" "you run: ./seats.sh"
fi
exit $bad
