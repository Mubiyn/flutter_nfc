# NFC Scanner — Revenue Model

## Current state: no revenue (by design)

NFC Scanner is **free and open-source** (MIT, `publish_to: 'none'`). There is **no** in-app purchase, subscription, advertising, or pricing in the codebase or docs. Firebase hosting (`nfc-scanner.web.app`) is a demo/marketing surface, not a paid product.

This is a legitimate and intentional model: the project's "return" is reputation, learning, portfolio value, and a contributor community — not cash.

The rest of this document describes **optional** revenue paths *if* the maintainer ever chooses to commercialize. None are implemented or committed.

## Optional path 1 — Open-core "Pro" tier

Keep the reader free; charge for clearly-additive power-user value.

| Free (forever) | Pro *(hypothetical)* |
|----------------|----------------------|
| Read NDEF/UID/tech, history, JSON share, Expert read/dumps (Android), Chameleon bridge | **Tag writing/encoding** (NDEF write — the biggest gap vs NFC Tools), advanced/bulk export (hex/CSV), cloud-synced history across devices, batch/automation workflows |

- **Mechanism:** one-time unlock or low-cost subscription via app-store IAP.
- **Why it works:** writing and cloud sync are genuinely additive; the free reader stays fully useful, avoiding OSS-community backlash.

## Optional path 2 — B2B / white-label license

License the engine/UI to businesses needing branded NFC reading:

- Asset tracking and inventory (read tags in the field)
- Access-control diagnostics (read/inspect cards)
- Field-service tools embedding NFC reading

- **Mechanism:** per-seat or per-deployment license, or a source/integration fee.
- **Why it works:** the clean `TagHandler` architecture and polished UX are reusable; companies pay to avoid building NFC plumbing.

## Optional path 3 — Support / consulting

- Paid support / SLA for commercial users
- Custom `TagHandler` development (new tag types, APDU/ISO7816 handlers)
- Integration services

- **Mechanism:** hourly/retainer or fixed-scope contracts.
- **Why it works:** monetizes maintainer expertise without changing the product's free nature.

## Pricing principles (if commercialized)

1. **Never gate the core reader** — it stays free and open-source.
2. **Charge only for additive value** — writing, cloud, bulk, B2B, support.
3. **Respect the community** — transparent boundary between free and Pro; no dark patterns.
4. **Add acceptable-use terms** — Expert-mode dumps/keys can enable card cloning; commercial offerings especially need clear legal disclaimers.

## Realistic assessment

For a single-maintainer OSS utility, the most plausible (and lowest-friction) revenue is a **modest Pro unlock led by tag writing + cloud history**, with **support/consulting** as opportunistic upside. B2B/white-label is the largest potential line but requires a sales motion that may exceed the project's intended scope. The honest baseline is **$0 — and that's fine**.
