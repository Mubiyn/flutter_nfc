# Contributing to NFC Scanner

Thank you for helping make NFC Scanner better!

## Adding a new tag handler

The app uses an extensible `TagHandler` pipeline. To support a new tag type:

1. Create a handler in `lib/features/scan/application/handlers/`:

```dart
import 'package:nfc_manager/nfc_manager.dart';
import '../../domain/nfc_models.dart';
import '../tag_handler_registry.dart';

class MyTagHandler implements TagHandler {
  @override
  String get id => 'my_tag';

  @override
  bool supports(NfcTag tag, TagHandlerContext ctx) {
    // Return true when this handler should run.
    return false;
  }

  @override
  Future<NfcTagSnapshot> handle(
    NfcTag tag,
    NfcTagSnapshot snapshot,
    TagHandlerContext ctx,
  ) async {
    // Read tag data and return an updated snapshot.
    return snapshot.copyWith(/* ... */);
  }
}
```

2. Register it in `TagHandlerRegistry` (`lib/features/scan/application/tag_handler_registry.dart`) **before** `UnsupportedTagHandler`.

3. Add UI strings to `lib/l10n/app_en.arb` — never hardcode user-visible text in widgets.

4. Add unit tests for parsing logic in `test/`.

5. Document platform limitations in README if the handler is Android-only or iOS-only.

## Design system rules

- All colors, spacing, motion, and sizes from `lib/core/design_system/tokens/`
- All user-visible strings from ARB / `AppLocalizations`
- Responsive layout via `LayoutBuilder` and `NfcBreakpointTokens` — not root `orientation` checks

## Chameleon Ultra external reader

For MIFARE Classic on iOS (and optional Android), the app supports **Chameleon Ultra** over BLE:

- Protocol: `lib/features/chameleon/protocol/` — binary frames over Nordic UART Service
- Transport: `lib/features/chameleon/transport/chameleon_ble_transport.dart`
- Dump logic: `lib/features/chameleon/mifare/chameleon_mifare_reader.dart`

Reference implementations: [ChameleonUltraGUI](https://github.com/GameTec-live/ChameleonUltraGUI), [ChameleonUltraDocs/protocol.md](https://github.com/RfidResearchGroup/ChameleonUltraDocs/blob/main/protocol.md).

## Verify before PR

```bash
dart analyze
flutter test
dart run build_runner build   # if you changed Drift tables
```

## Native extensions

Use method channel `com.nfcscanner/nfc_native` for platform-specific behavior. See:

- `android/.../MainActivity.kt`
- `ios/Runner/AppDelegate.swift`
- `lib/core/platform/nfc_native_channel.dart`

Prefer `nfc_manager` platform classes in Dart before adding native code.
