# NFC Scanner

Open-source Flutter NFC tag scanner with a token-driven UI, extensible tag-handler pipeline, and honest platform capability reporting.

## Features

- **Universal reader** — UID, technologies, parsed NDEF (text, URL, MIME)
- **Beautiful UI** — custom SVG scan frame, `flutter_animate` motion, responsive layout (compact / medium / expanded)
- **Scan history** — Drift/SQLite persistence with swipe-to-delete
- **Export** — share scans as JSON or hex dump
- **Expert mode** — raw hex viewer, MIFARE Classic sector dumps (Android), key dictionary import
- **Demo mode** — desktop/web runs with `FakeNfcScannerService`

## Platform matrix

| Capability | Android | iOS |
|------------|---------|-----|
| NDEF read | Yes | Yes |
| MIFARE Classic sectors | Yes (Expert) | **No** (built-in NFC) |
| MIFARE Ultralight / NTAG | Yes | Yes |
| ISO15693 | Yes | Yes (iOS 14+) |
| FeliCa | Yes | Yes |
| ISO7816 APDU | Yes | Yes (entitlements) |
| NFC in simulator | No | No |

**iOS cannot read MIFARE Classic** with the phone's built-in NFC — the app shows a clear message when applicable.

## Requirements

- Flutter SDK ^3.11.5
- Physical Android or iPhone with NFC for real tag testing
- Apple Developer Program for NFC entitlements on iOS devices

## Getting started

```bash
cd nfc_scanner
flutter pub get
dart run build_runner build
flutter run
```

## Project structure

```
lib/
├── app/                 # Router, providers, shell
├── core/
│   ├── design_system/   # Tokens, theme, components
│   ├── platform/        # Platform guards, native channel
│   └── result/          # Result<T> / Failure
├── features/
│   ├── scan/            # Domain, handlers, UI
│   ├── history/
│   ├── settings/
│   └── chameleon/       # Optional external BLE reader (advanced)
└── l10n/
```

## Manual device test checklist

- [ ] Android: scan NTAG/URL tag — NDEF URI shown
- [ ] Android: scan text NDEF tag
- [ ] Android: Expert mode + MIFARE Classic with known keys — sector dump
- [ ] iOS: scan NTAG — NDEF parsed
- [ ] History: scan appears, swipe delete works
- [ ] Share exports valid JSON
- [ ] Desktop/web: demo scan works without NFC hardware

## Optional: external reader (advanced)

iPhone built-in NFC **cannot** read MIFARE Classic sectors. If you own a **Chameleon Ultra**, you can enable it under **Settings → Advanced → External NFC reader**:

1. Turn on **External NFC reader**
2. Set reader source to **Chameleon Ultra** and connect over Bluetooth
3. On the **Scan** tab, tap **Start scanning**
4. **Hold the MIFARE tag on the Chameleon reader** (not on the phone)

The app uses the [Chameleon binary frame protocol](https://github.com/RfidResearchGroup/ChameleonUltraDocs/blob/main/protocol.md) over Nordic UART Service (NUS). Sector dumps appear in tag details; import key dictionaries in Expert mode for locked sectors.

Manual test (optional hardware):

- [ ] iOS + Chameleon Ultra: connect BLE, dump MIFARE Classic 1K with default keys

## License

MIT — see [LICENSE](LICENSE).
