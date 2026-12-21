#!/bin/bash
# Creates the six seats in your Band account, each a $MEO_TRANSPORT runtime working in the result
# repository, with its mandate as owner instructions and its model and effort (see config.sh).
# Skips seats that already exist. Band accepts this only from a person: run it in your own terminal.
set -euo pipefail
. "$(dirname "$0")/config.sh"
[ -d "$R/.git" ] || { echo "No result repository at $R. Run ./install.sh first."; exit 1; }
band whoami >/dev/null 2>&1 || { echo "Band is not signed in. Sign in to Band Desktop, then run ./band.sh."; exit 1; }
for a in $SEATS; do seat_model "$a" >/dev/null || exit 1; done
O=$(owner)
desc() {
  case $1 in
    planner)  echo "Runs the job: the requirement ledger, the order of work, rulings, and the final call" ;;
    builder)  echo "Writes the first working version of the service, its build file and run instructions" ;;
    checker)  echo "Writes acceptance checks from the spec and is the only seat that passes work" ;;
    tuner)    echo "Owns every outcome scored with a number and reviews the builder's diffs" ;;
    designer) echo "Owns every page a person sees" ;;
    critic)   echo "Uses the running pages in a browser at phone and desktop width and reports findings" ;;
  esac
}
for a in $SEATS; do
  if band list | grep "^$O/$a " >/dev/null; then echo "$a: exists"; continue; fi
  band agent create --handle "$a" --name "${a^}" --description "$(desc "$a")" \
    --transport "$MEO_TRANSPORT" --cwd "$MEO_HOME" --spawn-cwd "$R" \
    --runtime-model "$(seat_model "$a")" --runtime-effort "$(seat_effort "$a")" \
    --git-author-name "$a" --git-author-email "$a@factory.invalid" \
    --instructions-file "$HERE/factory/mandates/$a.md"
  echo "$a: created"
done
band list
