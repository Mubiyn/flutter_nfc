import '../../../../core/result/result.dart';
import '../domain/nfc_models.dart';

abstract interface class NfcScannerService {
  Future<Result<NfcAvailabilityInfo>> checkAvailability();
  Stream<ScanSessionState> sessionStates();
  Future<Result<NfcTagSnapshot>> scanOnce({Duration? timeout});
  Future<void> stopSession();
}
