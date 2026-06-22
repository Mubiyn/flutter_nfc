import 'package:flutter_test/flutter_test.dart';

import 'package:nfc_scanner/features/chameleon/protocol/chameleon_frame.dart';

void main() {
  test('encode and decode round-trip frame', () {
    final encoded = encodeChameleonFrame(2000, const []);
    expect(encoded.length, 10);
    expect(encoded[0], 0x11);
    expect(encoded[1], 0xEF);

    final decoder = ChameleonFrameDecoder();
    decoder.addBytes(encoded);
    final frame = decoder.tryTakeFrame();

    expect(frame, isNotNull);
    expect(frame!.command, 2000);
    expect(frame.data, isEmpty);
  });

  test('decoder reassembles split BLE chunks', () {
    final encoded = encodeChameleonFrame(
      2008,
      [0x60, 0x04, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF],
    );
    final decoder = ChameleonFrameDecoder();
    decoder.addBytes(encoded.sublist(0, 5));
    expect(decoder.tryTakeFrame(), isNull);
    decoder.addBytes(encoded.sublist(5));
    final frame = decoder.tryTakeFrame();
    expect(frame?.command, 2008);
    expect(frame?.data.length, 8);
  });

  test('sectorCountForSak detects 1K and 4K', () {
    expect(sectorCountForSak(0x08), 16);
    expect(sectorCountForSak(0x18), 40);
  });
}
