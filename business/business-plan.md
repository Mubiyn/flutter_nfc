# NFC Scanner — Business / Project Plan

> This document covers both the **current open-source reality** and **optional** commercialization paths. The project today is free, MIT-licensed, and has no monetization. Sections marked *(optional)* are speculative and should not be read as existing plans.

## 1. Executive summary

**NFC Scanner** is a polished, open-source Flutter app that reads NFC tags and presents their contents clearly: UID, technologies, parsed NDEF records (Text, URL, MIME), and — in Expert mode on Android — MIFARE Classic sector dumps with an importable key dictionary. It uniquely bridges to a **Chameleon Ultra** over BLE so iPhone users can read MIFARE Classic cards that iOS otherwise blocks, and it is honest about platform limitations rather than failing silently.

The project's value is as a **best-in-class, trustworthy, extensible reader** for hobbyists, makers, Android power users, security researchers, and open-source contributors. It stores scan history locally (Drift/SQLite), exports as JSON, and requires no account or cloud.

Commercially, NFC Scanner is a **free open-source utility today** — MIT-licensed, `publish_to: 'none'`, with no IAP, ads, or pricing. The sections below outline *optional* paths a maintainer could pursue (a Pro power-user tier, B2B/white-label, or support/consulting) without misrepresenting the current state.

## 2. Product overview

### What it does (implemented)
- **Scan** tab: start scanning → listening → reading → tag detected → auto-persist → view details
- Polling across ISO14443/15693/18092 via `nfc_manager`
- Handlers: tech metadata, NDEF, MIFARE Classic (Android + Expert), unsupported-tag fallback
- **Tag types (read):** NDEF (Text/URL/MIME), MIFARE Ultralight/NTAG, MIFARE Classic (Android Expert; iOS via Chameleon), DESFire/Plus (metadata on iOS), ISO15693, FeliCa, ISO7816 (detected)
- **History** tab: local Drift store, sort by scanned-at, tap for details, swipe-to-delete, clear history
- **Settings:** theme (System/Light/Dark), Expert mode (hex dump, sectors, import keys), external reader (Phone NFC vs Chameleon Ultra BLE), open-source licenses, platform-limitation copy
- **Tag details:** overview, NDEF records (copy / open link), sectors, share → JSON export

### Platforms
- **Android + iOS** for real NFC; **mobile-only** for full functionality (native SQLite).
- Web build exists as a **demo UI** with a fake scanner (no real NFC; SQLite FFI unsupported on web) — this is why NFC Scanner is excluded from the web deploy pipeline.

### Status
- Implemented: three-tab app, read pipeline, history, JSON share, Expert mode, Android Classic dumps, Chameleon Ultra integration, demo/fake scan, unit/widget tests, CI-style `dev.sh`.
- Partial/not wired: export-hex (backend only, no UI), ISO7816 APDU (detection only).
- **Not present:** any NFC write/encode/program flow; no roadmap or monetization spec in the repo.

## 3. The problem it solves

- Built-in phone NFC tools are fragmented, opaque, or hide platform limits (especially MIFARE Classic on iOS).
- Developers and power users need readable tag data (UID, technologies, NDEF, optional sector dumps) without juggling multiple apps.
- iPhone users are largely locked out of MIFARE Classic without external hardware.

## 4. Differentiators

- **Open-source (MIT)** and **contributor-friendly** (`TagHandler` extensibility).
- **Honest platform-limit reporting** vs apps that fail silently.
- **Polished, responsive UX** (custom scan frame, animations, bottom-nav → side-rail).
- **Expert tooling** (default + imported keys, sector dumps, hex viewer).
- **Chameleon Ultra bridge** for iPhone MIFARE Classic — rare in generic readers.
- **Local-first** history with JSON share — no account, no cloud.

## 5. Users

Hobbyists/makers, Android power users and security researchers, iOS users pairing a Chameleon Ultra, open-source contributors, and QA/demo viewers on web/desktop. See [market-analysis.md](market-analysis.md).

## 6. Optional commercialization paths *(speculative)*

> None of these exist today. They are mutually compatible options if the maintainer ever chose to monetize.

1. **Open-core "Pro" tier** — keep the reader free; charge for advanced power-user capabilities (tag **writing/encoding**, advanced/bulk export, cloud-synced history, batch workflows).
2. **B2B / white-label** — license the engine/UI to companies needing branded NFC reading (asset tracking, access-control diagnostics, field tools).
3. **Support / consulting** — paid support, custom `TagHandler` development, or integration services.

See [revenue-model.md](revenue-model.md) for how each could work.

## 7. Milestones

**Open-source (realistic next steps):**
- Wire export-hex UI; complete device-validation checklist; store release (Play Store / App Store with NFC entitlements).
- Add NFC **write/encode** (most-requested capability gap vs NFC Tools).
- Grow contributor base and `TagHandler` coverage.

**Optional commercial (only if pursued):**
- Define a Pro boundary; add IAP; pilot B2B/white-label interest.

## 8. Risks & considerations

| Risk | Note |
|------|------|
| No write support | Limits competitiveness vs NFC Tools; biggest feature gap |
| iOS NFC constraints | Requires Apple Developer entitlements; Classic needs Chameleon |
| Misuse (security/cloning) | Expert dumps + key dictionary can enable unauthorized card analysis; add acceptable-use disclaimers |
| Monetizing OSS | Risk of community friction; keep core free, charge for clearly-additive value |
| Mobile-only | No web product surface; positioning must stay mobile-utility |

## 9. Recommendation

Treat NFC Scanner as a **flagship open-source utility** that builds reputation and a contributor community. If monetization is ever desired, an **open-core Pro tier** (led by tag writing + advanced export) is the lowest-friction path, with B2B/white-label as an opportunistic upside. Add acceptable-use disclaimers given the Expert-mode capabilities.
