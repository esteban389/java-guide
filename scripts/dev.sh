#!/usr/bin/env bash
# Start the site on http://localhost:4321
set -euo pipefail
cd "$(dirname "$0")/../web"
export ASTRO_TELEMETRY_DISABLED=1
[[ -d node_modules ]] || npm install
exec npm run dev -- "$@"
