# NFC Scanner — Business Documentation

This folder contains the business strategy pack for **NFC Scanner**, an open-source (MIT), mobile-first Flutter **NFC tag reader** with a token-driven UI, an extensible `TagHandler` pipeline, local scan history, Expert mode (MIFARE Classic dumps on Android), optional Chameleon Ultra BLE bridge for iOS Classic, and honest platform-limitation reporting.

> Status note: NFC Scanner is currently a **free, MIT-licensed, no-monetization** open-source app (`publish_to: 'none'`, no IAP/ads/pricing). It is a **reader** (no tag-writing flows in the codebase) and is **mobile-only** for full functionality (native SQLite/FFI; the web build is a demo UI with a fake scanner). These documents lay out the *optional* commercial paths a maintainer could pursue, clearly separated from the project's current open-source reality.

## Documents

| Doc | Purpose |
|-----|---------|
| [business-plan.md](business-plan.md) | Positioning, product, optional commercialization paths, milestones, risks |
| [business-model-canvas.md](business-model-canvas.md) | The nine building blocks (open-source + optional commercial) |
| [revenue-model.md](revenue-model.md) | Candidate revenue options if commercialized (none today) |
| [market-analysis.md](market-analysis.md) | Users, competitors, positioning |
| [go-to-market.md](go-to-market.md) | Open-source distribution + optional Pro motion |
| [financial-projections.md](financial-projections.md) | Scenario model (OSS baseline vs optional Pro) |

## Snapshot

- **Category:** Developer/maker utility — NFC tag reader
- **Users:** Hobbyists/makers, Android power users & security researchers, iOS+Chameleon users, OSS contributors
- **Current model:** Free, open-source (MIT); **no monetization implemented**
- **Optional future revenue:** "Pro" power-user tier (write/encode, advanced export, cloud history), B2B/white-label, support/consulting — all hypothetical
- **Differentiator:** Open-source extensibility, honest platform-limit reporting, Expert tooling, Chameleon Ultra bridge for iPhone MIFARE Classic
- **Honesty note:** This pack distinguishes the real OSS project from speculative commercialization; nothing here implies a current paid product.
