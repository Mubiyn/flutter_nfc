import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';
import 'package:nfc_manager/nfc_manager_ios.dart';

import '../../../../core/platform/platform_capabilities.dart';
import '../../../../core/result/result.dart';
import '../domain/nfc_models.dart';
import 'nfc_scanner_service.dart';
import 'tag_handler_registry.dart';

class NfcManagerScannerService implements NfcScannerService {
  NfcManagerScannerService({
    required TagHandlerRegistry registry,
    this.expertMode = false,
    List<List<int>> keyDictionary = const [],
  }) : _registry = registry,
       _keyDictionary = keyDictionary;

  final TagHandlerRegistry _registry;
  final bool expertMode;
  final List<List<int>> _keyDictionary;

  final _stateController = StreamController<ScanSessionState>.broadcast();
  bool _sessionActive = false;

  @override
  Stream<ScanSessionState> sessionStates() => _stateController.stream;

  void _emit(ScanSessionState state) {
    if (!_stateController.isClosed) {
      _stateController.add(state);
    }
  }

  @override
  Future<Result<NfcAvailabilityInfo>> checkAvailability() async {
    if (!isMobileNfcPlatform) {
      return const Ok(NfcAvailabilityInfo(status: NfcAvailabilityStatus.unsupported));
    }
    try {
      final availability = await NfcManager.instance.checkAvailability();
      final status = switch (availability) {
        NfcAvailability.enabled => NfcAvailabilityStatus.enabled,
        NfcAvailability.disabled => NfcAvailabilityStatus.disabled,
        NfcAvailability.unsupported => NfcAvailabilityStatus.unsupported,
      };
      return Ok(NfcAvailabilityInfo(status: status));
    } catch (e) {
      return Err(NfcUnavailableFailure(e.toString()));
    }
  }

  @override
  Future<Result<NfcTagSnapshot>> scanOnce({Duration? timeout}) async {
    final availability = await checkAvailability();
    if (availability is Err<NfcAvailabilityInfo>) {
      return Err(availability.failure);
    }
    final info = (availability as Ok<NfcAvailabilityInfo>).value;
    if (!info.canScan) {
      return Err(
        NfcUnavailableFailure(
          info.status == NfcAvailabilityStatus.disabled ? 'nfc_disabled' : 'nfc_unavailable',
        ),
      );
    }

    final completer = Completer<Result<NfcTagSnapshot>>();
    _emit(ScanSessionState.listening);

    try {
      await NfcManager.instance.startSession(
        pollingOptions: {
          NfcPollingOption.iso14443,
          NfcPollingOption.iso15693,
          NfcPollingOption.iso18092,
        },
        noPlatformSoundsAndroid: true,
        alertMessageIos: 'Hold your device near the tag',
        onDiscovered: (tag) async {
          if (completer.isCompleted) return;
          _emit(ScanSessionState.reading);
          try {
            final snapshot = await _registry.processTag(
              tag: tag,
              expertMode: expertMode,
              keyDictionary: _keyDictionary,
            );
            await NfcManager.instance.stopSession(alertMessageIos: 'Tag read successfully');
            _sessionActive = false;
            _emit(ScanSessionState.success(snapshot));
            completer.complete(Ok(snapshot));
          } catch (e) {
            await NfcManager.instance.stopSession(errorMessageIos: 'Failed to read tag');
            _sessionActive = false;
            final failure = NfcSessionFailure(e.toString());
            _emit(ScanSessionState.error(failure.message));
            completer.complete(Err(failure));
          }
        },
        onSessionErrorIos: (error) {
          if (completer.isCompleted) return;
          _sessionActive = false;
          final failure = NfcSessionFailure(error.message);
          _emit(ScanSessionState.error(failure.message));
          completer.complete(Err(failure));
        },
      );
      _sessionActive = true;
    } catch (e) {
      return Err(NfcSessionFailure(e.toString()));
    }

    final timer = timeout != null
        ? Timer(timeout, () {
            if (!completer.isCompleted) {
              stopSession();
              final failure = NfcSessionFailure('timeout');
              _emit(ScanSessionState.error(failure.message));
              completer.complete(Err(failure));
            }
          })
        : null;

    final result = await completer.future;
    timer?.cancel();
    return result;
  }

  @override
  Future<void> stopSession() async {
    if (!_sessionActive) return;
    try {
      await NfcManager.instance.stopSession();
    } catch (_) {}
    _sessionActive = false;
    _emit(ScanSessionState.idle);
  }

  void dispose() {
    _stateController.close();
  }
}

String formatUid(List<int> bytes) {
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(':').toUpperCase();
}

List<String> detectTechnologies(NfcTag tag) {
  final techs = <String>[];
  if (defaultTargetPlatform == TargetPlatform.android) {
    final androidTag = NfcTagAndroid.from(tag);
    if (androidTag != null) techs.addAll(androidTag.techList);
    if (NfcAAndroid.from(tag) != null) techs.add('NfcA');
    if (NfcBAndroid.from(tag) != null) techs.add('NfcB');
    if (NfcFAndroid.from(tag) != null) techs.add('NfcF');
    if (NfcVAndroid.from(tag) != null) techs.add('NfcV');
    if (IsoDepAndroid.from(tag) != null) techs.add('IsoDep');
    if (MifareClassicAndroid.from(tag) != null) techs.add('MifareClassic');
    if (MifareUltralightAndroid.from(tag) != null) techs.add('MifareUltralight');
  } else if (defaultTargetPlatform == TargetPlatform.iOS) {
    if (MiFareIos.from(tag) != null) techs.add('MiFare');
    if (Iso7816Ios.from(tag) != null) techs.add('Iso7816');
    if (Iso15693Ios.from(tag) != null) techs.add('Iso15693');
    if (FeliCaIos.from(tag) != null) techs.add('FeliCa');
  }
  return techs.toSet().toList();
}

List<int> extractUid(NfcTag tag) {
  if (defaultTargetPlatform == TargetPlatform.android) {
    return NfcTagAndroid.from(tag)?.id.toList() ?? const [];
  }
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    final mifare = MiFareIos.from(tag);
    if (mifare != null) return mifare.identifier.toList();
    final iso7816 = Iso7816Ios.from(tag);
    if (iso7816 != null) return iso7816.identifier.toList();
    final iso15693 = Iso15693Ios.from(tag);
    if (iso15693 != null) return iso15693.identifier.toList();
    final felica = FeliCaIos.from(tag);
    if (felica != null) return felica.currentIDm.toList();
  }
  return const [];
}
