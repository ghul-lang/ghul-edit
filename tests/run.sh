#!/usr/bin/env bash
# Builds the editor and runs all its tests.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

ghul test
(cd ../command && ghul build)
./terminal.sh
