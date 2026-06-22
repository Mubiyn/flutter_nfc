import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../transport/chameleon_ble_transport.dart';

class ChameleonConnectionState {
  const ChameleonConnectionState({
    this.connectedDeviceId,
    this.connectedDeviceName,
    this.isConnecting = false,
    this.error,
  });

  final String? connectedDeviceId;
  final String? connectedDeviceName;
  final bool isConnecting;
  final String? error;

  bool get isConnected => connectedDeviceId != null;

  ChameleonConnectionState copyWith({
    String? connectedDeviceId,
    String? connectedDeviceName,
    bool? isConnecting,
    String? error,
    bool clearDevice = false,
    bool clearError = false,
  }) {
    return ChameleonConnectionState(
      connectedDeviceId: clearDevice ? null : (connectedDeviceId ?? this.connectedDeviceId),
      connectedDeviceName:
          clearDevice ? null : (connectedDeviceName ?? this.connectedDeviceName),
      isConnecting: isConnecting ?? this.isConnecting,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

final chameleonTransportProvider = Provider<ChameleonBleTransport>((ref) {
  final transport = ChameleonBleTransport();
  ref.onDispose(() => transport.disconnect());
  return transport;
});

final chameleonConnectionProvider =
    NotifierProvider<ChameleonConnectionNotifier, ChameleonConnectionState>(
  ChameleonConnectionNotifier.new,
);

class ChameleonConnectionNotifier extends Notifier<ChameleonConnectionState> {
  @override
  ChameleonConnectionState build() => const ChameleonConnectionState();

  ChameleonBleTransport get _transport => ref.read(chameleonTransportProvider);

  Future<List<ChameleonDeviceInfo>> scanDevices() async {
    return _transport.scan();
  }

  Future<void> connect(ChameleonDeviceInfo device) async {
    state = state.copyWith(isConnecting: true, clearError: true);
    try {
      await _transport.connect(device.device);
      state = ChameleonConnectionState(
        connectedDeviceId: device.id,
        connectedDeviceName: device.name,
      );
    } catch (e) {
      state = ChameleonConnectionState(
        isConnecting: false,
        error: e.toString(),
      );
    }
  }

  Future<void> disconnect() async {
    await _transport.disconnect();
    state = const ChameleonConnectionState();
  }
}

enum ScanSource { phoneNfc, chameleonUltra }
