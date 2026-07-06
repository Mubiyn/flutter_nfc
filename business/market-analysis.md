# NFC Scanner — Market Analysis

## 1. Market context

NFC utility apps serve a steady, global niche: makers, hobbyists, developers, and security researchers who read, inspect, and (in other apps) write NFC tags. The category is mature on Android (rich tooling) and constrained on iOS (Apple limits, especially MIFARE Classic). Demand is durable but the segment is small and price-sensitive — most users expect free tools, monetized by a minority of power users.

## 2. Users / segments

| Segment | Need | Monetization potential |
|---------|------|------------------------|
| Hobbyists / makers | Read NTAG/URL/text tags | Low (free) |
| Android power users / researchers | Expert dumps, key dictionary | Moderate (Pro) |
| iOS + Chameleon users | Read Classic via external HW | Moderate (Pro) |
| OSS contributors | Extensible codebase | None (value = contributions) |
| Businesses *(optional)* | Branded NFC reading | High (B2B/white-label) |

## 3. Competitive landscape

| Competitor | Type | NFC Scanner position |
|------------|------|----------------------|
| **NFC Tools** | Read/write/tasks, broad Android | The benchmark; NFC Scanner currently **read-only** (write is the key gap) |
| **NXP TagWriter** | Tag programming, NXP-focused | NFC Scanner is reader + open-source |
| **NXP TagInfo** | Tag identification + NDEF read | Comparable read; NFC Scanner adds Expert + Chameleon + OSS |
| **MIFARE Classic Tool (MCT)** | Classic dumps, key dictionaries | Closest to Expert mode; NFC Scanner adds polished cross-platform UX |
| **ChameleonUltraGUI** | Chameleon companion | Overlaps on Classic-via-Chameleon |

## 4. Positioning

NFC Scanner is the **polished, open-source, honest NFC reader** — clean UX, transparent platform limits, Expert tooling, and a unique iPhone-MIFARE-Classic bridge via Chameleon Ultra. Its credible wedge vs incumbents is **openness + UX + honesty**, not feature breadth (it lacks writing today).

## 5. Differentiators

1. **Open-source (MIT)** + extensible `TagHandler` pipeline.
2. **Honest platform-limit reporting**.
3. **Polished, responsive, token-driven UI**.
4. **Chameleon Ultra bridge** for iOS Classic.
5. **Local-first**, no-account, JSON export.

## 6. Gaps vs market

- **No tag writing/encoding** — the single biggest competitive gap (NFC Tools' core strength).
- **Mobile-only** — no web product surface (native SQLite).
- **iOS limits** — Classic requires external hardware.

## 7. Realistic market conclusion

The addressable *paying* market is small and concentrated in power users and a few B2B use cases. NFC Scanner's strongest strategy is to be the **reference open-source reader** (reputation + community), optionally adding a **Pro tier led by tag writing** to monetize the power-user minority. It is not a venture-scale business on its own, but a high-quality utility and portfolio/community asset with modest optional upside.
