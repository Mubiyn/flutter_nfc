# NFC Scanner — Go-to-Market Strategy

> Today this is open-source distribution, not a commercial GTM. Commercial motions below are *(optional)*.

## 1. Strategy in one line

Distribute as a **free, open-source NFC reader** to build reputation and a contributor community; *(optionally)* add a Pro tier and B2B/white-label motion later if monetization is desired.

## 2. Open-source distribution (current)

- **GitHub** — MIT repo; clear README with platform-limit matrix; contributor-friendly `TagHandler` docs.
- **App stores** — release to Play Store and App Store (requires Apple NFC entitlements + the device-validation checklist in the README).
- **Demo** — Firebase-hosted web UI (`nfc-scanner.web.app`) for previewing the app with a fake scanner.
- **Communities** — maker forums, NFC/RFID and security-research communities, Chameleon Ultra user groups.

## 3. Growth levers (OSS)

- **Feature credibility:** add NFC **write/encode** to close the gap with NFC Tools — the most-requested capability.
- **Contributor flywheel:** good docs + clean architecture attract `TagHandler` contributions (new tag types, APDU/ISO7816).
- **Trust:** honest platform-limit reporting and open-source transparency earn recommendations.
- **Content:** how-to guides (reading Classic on iPhone via Chameleon; using Expert mode responsibly) for SEO + community.

## 4. Optional commercial motions *(speculative)*

**Pro tier (open-core):**
- Trigger upgrade at the moments power users feel limits: writing a tag, exporting in bulk, syncing history across devices.
- Sell via app-store IAP; keep the reader free.

**B2B / white-label:**
- Outbound to companies in asset tracking, access-control diagnostics, and field service.
- Pitch the reusable engine/UI; price per-seat or per-deployment.

**Support / consulting:**
- Offer paid support and custom handler development to commercial users.

## 5. KPIs

| Mode | Metric |
|------|--------|
| OSS | GitHub stars/forks, contributors, app-store installs/ratings, retention |
| Community | PRs merged, tag-type coverage, issues resolved |
| *(optional)* Pro | Free→Pro conversion, Pro ARPU |
| *(optional)* B2B | Pipeline, deployments, license revenue |

## 6. Responsible-use note

Because Expert mode exposes MIFARE Classic dumps and a key dictionary (which can enable card analysis/cloning), any GTM — especially commercial — should foreground **acceptable-use disclaimers** and lawful-use guidance.

## 7. Recommendation

Lead with open-source excellence and the **tag-writing milestone**; let reputation and community compound. Pursue Pro/B2B only opportunistically, and only in ways that keep the core reader free and the community onside.
