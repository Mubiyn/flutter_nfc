# Self-contained Firebase Hosting deploy for NFC Scanner (moves with this repo).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

FB=(npx --yes firebase-tools@latest)
ensure_only=false

for arg in "$@"; do
  [[ "$arg" == "--ensure-only" ]] && ensure_only=true
done

_ensure_firebase_hosting_site() {
  eval "$(python3 - <<'PY'
import json
from pathlib import Path

project = json.loads(Path(".firebaserc").read_text())["projects"]["default"]
hosting = json.loads(Path("firebase.json").read_text())["hosting"]
site = hosting[0]["site"] if isinstance(hosting, list) else hosting["site"]
print(f"PROJECT_ID={json.dumps(project)}")
print(f"SITE_ID={json.dumps(site)}")
PY
)"

  if [[ -z "$SITE_ID" ]]; then
    echo "Could not read hosting.site from firebase.json" >&2
    exit 1
  fi

  echo "Checking Hosting site '${SITE_ID}' in project '${PROJECT_ID}'…"

  sites_json="$("${FB[@]}" hosting:sites:list --project "$PROJECT_ID" --json)"
  site_exists="$(SITE_ID="$SITE_ID" SITES_JSON="$sites_json" python3 - <<'PY'
import json, os, sys

site_id = os.environ["SITE_ID"]
data = json.loads(os.environ["SITES_JSON"])
ids = [s["name"].rsplit("/", 1)[-1] for s in data["result"]["sites"]]
sys.stdout.write("yes" if site_id in ids else "no")
PY
)"

  if [[ "$site_exists" != "yes" ]]; then
    echo "Creating site '${SITE_ID}'…"
    "${FB[@]}" hosting:sites:create "$SITE_ID" --project "$PROJECT_ID"
    echo "Site URL: https://${SITE_ID}.web.app"
  else
    echo "Site '${SITE_ID}' already exists."
  fi
}

_ensure_firebase_hosting_site

if $ensure_only; then
  exit 0
fi

echo "Deploying…"
"${FB[@]}" deploy --only hosting
