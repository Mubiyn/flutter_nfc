import 'package:flutter_test/flutter_test.dart';

import 'package:nfc_scanner/features/scan/application/fake_nfc_scanner_service.dart';
import 'package:nfc_scanner/features/scan/domain/nfc_models.dart';

void main() {
  test('FakeNfcScannerService returns demo tag', () async {
    final service = FakeNfcScannerService(delay: Duration.zero);
    final result = await service.scanOnce();
    expect(result.isOk, isTrue);
    final snapshot = result.valueOrNull!;
    expect(snapshot.uid, isNotEmpty);
    expect(snapshot.ndefRecords, isNotEmpty);
  });

  test('NfcTagSnapshot serializes to JSON', () {
    final snapshot = FakeNfcScannerService.sampleTag;
    final json = snapshot.toJson();
    final restored = NfcTagSnapshot.fromJson(json);
    expect(restored.uid, snapshot.uid);
    expect(restored.ndefRecords.length, snapshot.ndefRecords.length);
  });
}
