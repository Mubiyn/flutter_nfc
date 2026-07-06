#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

deploy=false
for arg in "$@"; do
  [[ "$arg" == "--deploy" ]] && deploy=true
done

flutter pub get
dart run build_runner build
dart analyze
flutter test
flutter build web --release
test -f build/web/index.html

if $deploy; then
  bash tool/firebase_deploy.sh
fi
