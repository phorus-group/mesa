#!/bin/bash
set -euo pipefail

venv="$RUNNER_TEMP/python"
python3 -m venv "$venv"
"$venv/bin/pip" install --quiet mako packaging pyyaml

# Export packages via PYTHONPATH rather than prepending the venv bin dir to
# PATH.  Putting the venv on PATH causes meson to record the venv Python path
# in the build artifact; that path does not exist in the separate test job
# that restores the artifact, breaking every Python-based test.
python_version=$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
echo "PYTHONPATH=$venv/lib/python${python_version}/site-packages" >> "$GITHUB_ENV"
