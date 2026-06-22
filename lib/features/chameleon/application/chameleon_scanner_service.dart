import '../../../../core/result/result.dart';
import '../../scan/application/nfc_scanner_service.dart';
import '../../scan/domain/nfc_models.dart';
import '../mifare/chameleon_mifare_reader.dart';
import '../transport/chameleon_ble_transport.dart';

class ChameleonScannerService implements NfcScannerService {
  ChameleonScannerService({
    required ChameleonBleTransport transport,
    required List<List<int>> keyDictionary,
  }) : _transport = transport,
       _keys = keyDictionary;

  final ChameleonBleTransport _transport;
  final List<List<int>> _keys;

  @override
  Future<Result<NfcAvailabilityInfo>> checkAvailability() async {
    if (_transport.isConnected) {
      return const Ok(NfcAvailabilityInfo(status: NfcAvailabilityStatus.enabled));
    }
    return const Ok(NfcAvailabilityInfo(status: NfcAvailabilityStatus.unsupported));
  }

  @override
  Stream<ScanSessionState> sessionStates() => const Stream.empty();

  @override
  Future<Result<NfcTagSnapshot>> scanOnce({Duration? timeout}) async {
    final client = _transport.client;
    if (client == null) {
      return const Err(NfcUnavailableFailure('chameleon_not_connected'));
    }

    final reader = ChameleonMifareReader(client);
    try {
      final snapshot = await reader.dumpClassic(keyDictionary: _keys);
      return Ok(snapshot);
    } on StateError catch (e) {
      return Err(NfcSessionFailure(e.message));
    } catch (e) {
      return Err(NfcSessionFailure(e.toString()));
    } finally {
      await reader.enterEmulatorMode();
    }
  }

  @override
  Future<void> stopSession() async {}
}
