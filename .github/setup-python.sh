#!/bin/bash
set -euo pipefail

venv="$RUNNER_TEMP/python"
python3 -m venv "$venv"
"$venv/bin/pip" install --quiet mako packaging pyyaml
echo "$venv/bin" >> "$GITHUB_PATH"
