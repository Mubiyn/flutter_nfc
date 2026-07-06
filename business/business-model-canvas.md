# NFC Scanner — Business Model Canvas

> The project today is free, MIT-licensed, and unmonetized. This canvas covers the **open-source model as it exists** plus *(optional)* commercial blocks, clearly marked.

## 1. Customer segments

- **Hobbyists / makers** — scan NTAG/URL/text tags.
- **Android power users / security researchers** — Expert mode, key dictionary, MIFARE Classic dumps.
- **iOS users with MIFARE Classic cards** — via Chameleon Ultra.
- **Open-source contributors** — extend `TagHandler` implementations.
- **QA / demo viewers** — web/desktop fake-scan UI.
- *(optional)* **Businesses** needing branded/embedded NFC reading.

## 2. Value propositions

| Segment | Value |
|---------|-------|
| Hobbyists | Clear, reliable tag reading; local history; no account |
| Power users | Expert dumps, key import, hex viewer |
| iOS users | Chameleon Ultra bridge for Classic |
| Contributors | Clean, extensible, MIT-licensed codebase |
| *(optional)* Businesses | White-label NFC reading engine/UI |

## 3. Channels

- GitHub repository (MIT, open-source)
- App stores (Play Store / App Store — release pending entitlements/validation)
- Firebase-hosted demo UI (`nfc-scanner.web.app`)
- Maker/security communities, forums, and word of mouth
- *(optional)* direct B2B outreach for white-label

## 4. Customer relationships

- Community-driven (issues, PRs, contributions)
- Self-serve install and use; no account
- *(optional)* paid support / SLA for commercial users

## 5. Revenue streams

- **Today: none** (free, MIT, `publish_to: 'none'`).
- *(optional)* Open-core **Pro** (write/encode, advanced export, cloud history)
- *(optional)* **B2B/white-label** license
- *(optional)* **Support/consulting** / custom `TagHandler` development

See [revenue-model.md](revenue-model.md).

## 6. Key resources

- The open-source codebase and `TagHandler` architecture
- Chameleon Ultra BLE integration
- Maintainer time and contributor community
- Brand/domain (`nfcscanner.dev`)

## 7. Key activities

- Maintaining the read pipeline and platform-limit accuracy
- Reviewing contributions; expanding tag-type coverage
- (Realistic next) adding NFC write/encode; store release
- *(optional)* building and supporting commercial tiers

## 8. Key partners

- `nfc_manager` / `ndef` library ecosystem
- Chameleon Ultra hardware ecosystem
- Apple Developer Program (iOS NFC entitlements)
- Flutter/Drift/Riverpod open-source ecosystem

## 9. Cost structure

- **Today:** maintainer time + minimal hosting (demo).
- *(optional, if commercial)*: cloud sync infra, store/dev-program fees, support staffing, B2B sales.

**Logic:** as an OSS utility, "cost" is primarily maintainer effort; reputation and contributor leverage are the returns. Any commercial layer should fund itself via clearly-additive Pro/B2B value without gating the free core.
