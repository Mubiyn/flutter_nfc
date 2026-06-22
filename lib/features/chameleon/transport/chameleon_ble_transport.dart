import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../protocol/chameleon_client.dart';
import '../protocol/chameleon_frame.dart';

class ChameleonDeviceInfo {
  const ChameleonDeviceInfo({
    required this.id,
    required this.name,
    required this.device,
  });

  final String id;
  final String name;
  final BluetoothDevice device;
}

class ChameleonBleTransport {
  ChameleonBleTransport();

  BluetoothDevice? _device;
  ChameleonClient? _client;
  StreamSubscription<List<int>>? _notifySub;

  bool get isConnected => _device != null && _client != null;

  ChameleonClient? get client => _client;

  static bool isChameleonName(String name) {
    final lower = name.toLowerCase();
    return lower.startsWith('chameleonultra') ||
        lower.startsWith('chameleon ultra') ||
        lower.startsWith('cu-');
  }

  Future<List<ChameleonDeviceInfo>> scan({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (kIsWeb) return const [];

    final seen = <String>{};
    final devices = <ChameleonDeviceInfo>[];

    final sub = FlutterBluePlus.scanResults.listen((results) {
      for (final r in results) {
        final name = r.device.platformName;
        if (name.isEmpty || !isChameleonName(name)) continue;
        if (seen.add(r.device.remoteId.str)) {
          devices.add(
            ChameleonDeviceInfo(
              id: r.device.remoteId.str,
              name: name,
              device: r.device,
            ),
          );
        }
      }
    });

    await FlutterBluePlus.startScan(
      timeout: timeout,
      withServices: [Guid(ChameleonBleUuids.nusService)],
    );
    await Future<void>.delayed(timeout);
    await sub.cancel();

    return devices;
  }

  Future<void> connect(BluetoothDevice device) async {
    await disconnect();
    await device.connect(timeout: const Duration(seconds: 12));
    await device.requestMtu(247);
    final services = await device.discoverServices();

    BluetoothCharacteristic? rx;
    BluetoothCharacteristic? tx;
    for (final service in services) {
      if (service.uuid != Guid(ChameleonBleUuids.nusService)) continue;
      for (final c in service.characteristics) {
        if (c.uuid == Guid(ChameleonBleUuids.rxCharacteristic)) rx = c;
        if (c.uuid == Guid(ChameleonBleUuids.txCharacteristic)) tx = c;
      }
    }

    if (rx == null || tx == null) {
      await device.disconnect();
      throw StateError('Chameleon NUS characteristics not found');
    }

    await tx.setNotifyValue(true);
    final notifications = StreamController<List<int>>.broadcast();
    _notifySub = tx.onValueReceived.listen(notifications.add);

    final client = ChameleonClient();
    client.bindTransport(
      write: (frame) => rx!.write(frame, withoutResponse: false),
      notifications: notifications.stream,
    );

    _device = device;
    _client = client;
  }

  Future<void> disconnect() async {
    await _notifySub?.cancel();
    _notifySub = null;
    _client?.dispose();
    _client = null;
    final device = _device;
    _device = null;
    if (device != null) {
      try {
        await device.disconnect();
      } catch (_) {}
    }
  }
}
