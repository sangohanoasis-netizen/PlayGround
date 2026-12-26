#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
PROJECT_DIR="$(pwd -P)"
PORT="${PORT:-3000}"
export PORT

run_timed() {
  echo "+ $*" >&2
  /usr/bin/time -p "$@"
}

mkdir -p "${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
DEPLOYMENT_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"

run_timed npm install --no-audit --no-fund
run_timed npm run build

DIST_DIR="$PROJECT_DIR/dist"
mkdir -p "$DIST_DIR"
python3 - "$DEPLOYMENT_DIR/deployment-output.json" "$PROJECT_DIR" "$DIST_DIR" <<'PYCODE'
import json, sys
out, project, directory = sys.argv[1:]
with open(out, "w", encoding="utf-8") as f:
    json.dump({"project": project, "directory": directory}, f)
PYCODE

exec /usr/bin/time -p python3 -m http.server "$PORT" --directory "$DIST_DIR" --bind 0.0.0.0
