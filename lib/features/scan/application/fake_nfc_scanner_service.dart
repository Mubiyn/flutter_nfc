import 'dart:async';

import '../../../../core/result/result.dart';
import '../domain/nfc_models.dart';
import 'nfc_scanner_service.dart';

class FakeNfcScannerService implements NfcScannerService {
  FakeNfcScannerService({this.delay = const Duration(milliseconds: 900)});

  final Duration delay;
  final _stateController = StreamController<ScanSessionState>.broadcast();

  static final sampleTag = NfcTagSnapshot(
    id: 'demo-ntag215',
    scannedAt: DateTime.now(),
    uid: '04:5E:12:8A:BC:2D:80',
    technologies: const ['NfcA', 'Ndef', 'MifareUltralight'],
    techDetails: const {
      'atqa': '0044',
      'sak': '00',
      'tagType': 'NTAG215',
    },
    tagTypeHint: 'NTAG215',
    ndefRecords: const [
      NdefRecordView(
        kind: NdefRecordKind.uri,
        displayValue: 'https://nfcscanner.dev/demo',
      ),
      NdefRecordView(
        kind: NdefRecordKind.text,
        displayValue: 'Hello from demo mode',
        languageCode: 'en',
      ),
    ],
    rawNdefBytes: const [
      0xD1, 0x01, 0x15, 0x55, 0x01, 0x6E, 0x66, 0x63,
    ],
  );

  @override
  Future<Result<NfcAvailabilityInfo>> checkAvailability() async {
    return const Ok(NfcAvailabilityInfo(status: NfcAvailabilityStatus.enabled));
  }

  @override
  Stream<ScanSessionState> sessionStates() => _stateController.stream;

  @override
  Future<Result<NfcTagSnapshot>> scanOnce({Duration? timeout}) async {
    _stateController.add(ScanSessionState.listening);
    await Future<void>.delayed(delay ~/ 2);
    _stateController.add(ScanSessionState.reading);
    await Future<void>.delayed(delay ~/ 2);
    final snapshot = sampleTag.copyWith(scannedAt: DateTime.now());
    _stateController.add(ScanSessionState.success(snapshot));
    return Ok(snapshot);
  }

  @override
  Future<void> stopSession() async {
    _stateController.add(ScanSessionState.idle);
  }

  void dispose() => _stateController.close();
}
