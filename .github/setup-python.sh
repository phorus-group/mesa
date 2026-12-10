#!/bin/bash
set -euo pipefail

venv="$RUNNER_TEMP/python"
python3 -m venv "$venv"
"$venv/bin/pip" install --quiet mako packaging pyyaml

# Ensure a versioned python3.X symlink exists; meson resolves the venv path
# during configure and stores it, so the binary must exist at test time too.
py_minor=$("$venv/bin/python3" -c "import sys; print(sys.version_info.minor)")
ln -sf python3 "$venv/bin/python3.$py_minor"

echo "$venv/bin" >> "$GITHUB_PATH"
