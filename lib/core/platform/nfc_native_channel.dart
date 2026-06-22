import 'package:flutter/services.dart';

abstract final class NfcNativeChannel {
  static const _channel = MethodChannel('com.nfcscanner/nfc_native');

  static Future<void> lightHaptic() => _channel.invokeMethod<void>('lightHaptic');

  static Future<void> successHaptic() => _channel.invokeMethod<void>('successHaptic');
}
