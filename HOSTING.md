# Hosting NFC Scanner on Firebase

Site **`nfc-scanner`** in project **`xtractor-78c0f`** → `https://nfc-scanner.web.app`

Deploy files in this repo only: `firebase.json`, `.firebaserc`, `tool/firebase_deploy.sh`, `.github/workflows/deploy.yml`.

## One-time GitHub setup

**Settings → Secrets and variables → Actions**

| Type | Name | Value |
|------|------|--------|
| Secret | `FIREBASE_SERVICE_ACCOUNT` | Full service-account JSON (Firebase Console → Project settings → Service accounts → Generate key) |
| Variable | `ENABLE_FIREBASE_DEPLOY` | `true` |

Until both are set, CI runs but the deploy job is skipped.

## Local deploy

```bash
npx --yes firebase-tools@latest login
./dev.sh --deploy
```

`tool/firebase_deploy.sh` reads `hosting.site` from `firebase.json`, creates the site in Firebase if missing, then deploys `build/web`.

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `firebaseServiceAccount` missing | Add `FIREBASE_SERVICE_ACCOUNT` secret |
| Deploy job skipped | Set `ENABLE_FIREBASE_DEPLOY=true` |
| Site not found | Re-run `./dev.sh --deploy` (auto-creates the site) |
