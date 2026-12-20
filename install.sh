#!/bin/bash
# Installs everything outside Band: the event kit, a Python with the harness and a browser,
# the `factory-python` command the seats call by name, and an empty result repository.
# Safe to run again. Touches no Band state and posts nothing.
set -euo pipefail
. "$(dirname "$0")/config.sh"
mkdir -p "$MEO_HOME" "$MEO_RUN/checks" "$MEO_BIN"

[ -d "$MEO_KIT/.git" ] || git clone "$MEO_KIT_URL" "$MEO_KIT"

V=$MEO_HOME/.venv
if [ ! -x "$V/bin/python" ]; then
  if command -v uv >/dev/null; then uv venv --python 3.12 "$V"
  else python3 -m venv "$V"; fi
fi
if command -v uv >/dev/null; then uv pip install --python "$V/bin/python" -r "$MEO_KIT/harness/requirements.txt"
else "$V/bin/python" -m pip install -r "$MEO_KIT/harness/requirements.txt"; fi
PLAYWRIGHT_BROWSERS_PATH=$MEO_HOME/ms-playwright "$V/bin/python" -m playwright install chromium

cat > "$MEO_BIN/factory-python" <<EOF
#!/bin/sh
export PLAYWRIGHT_BROWSERS_PATH=$MEO_HOME/ms-playwright
unset PYTHONHOME PYTHONPATH
exec $V/bin/python "\$@"
EOF
chmod +x "$MEO_BIN/factory-python"

if [ ! -d "$R/.git" ]; then mkdir -p "$R" && git -C "$R" init -q -b main; fi

echo
echo "Installed. Kit: $MEO_KIT  Result repository: $R"
case ":$PATH:" in *":$MEO_BIN:"*) ;; *) echo "Add $MEO_BIN to PATH before you start Band: export PATH=\"$MEO_BIN:\$PATH\"";; esac
echo "Next: ./check.sh"
