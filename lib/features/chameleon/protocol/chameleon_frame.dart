import 'dart:typed_data';

/// Nordic UART Service UUIDs used by Chameleon Ultra.
abstract final class ChameleonBleUuids {
  static const nusService = '6e400001-b5a3-f393-e0a9-e50e24dcca9e';
  static const rxCharacteristic = '6e400002-b5a3-f393-e0a9-e50e24dcca9e';
  static const txCharacteristic = '6e400003-b5a3-f393-e0a9-e50e24dcca9e';
}

/// Chameleon binary frame command IDs (subset used for MIFARE Classic reads).
abstract final class ChameleonCommand {
  static const changeDeviceMode = 1001;
  static const hf14aScan = 2000;
  static const mf1DetectSupport = 2001;
  static const mf1AuthOneKeyBlock = 2007;
  static const mf1ReadOneBlock = 2008;
  static const mf1CheckKeysOnBlock = 2015;
}

/// Response status codes from Chameleon firmware.
abstract final class ChameleonStatus {
  static const hfTagOk = 0x00;
  static const hfTagNo = 0x01;
  static const mfErrAuth = 0x06;
  static const success = 0x68;
  static const deviceModeError = 0x66;
}

/// MIFARE key types for auth commands.
abstract final class MifareKeyType {
  static const keyA = 0x60;
  static const keyB = 0x61;
}

const int _sof = 0x11;
const int _lrc1 = 0xef;

int chameleonLrc(List<int> bytes) {
  var sum = 0;
  for (final b in bytes) {
    sum = (sum + b) & 0xFF;
  }
  return (0x100 - sum) & 0xFF;
}

Uint8List encodeChameleonFrame(int command, List<int> payload) {
  if (payload.length > 512) {
    throw ArgumentError('Chameleon payload exceeds 512 bytes');
  }
  final len = payload.length;
  final frame = Uint8List(10 + len);
  final bd = ByteData.sublistView(frame);
  bd.setUint8(0, _sof);
  bd.setUint8(1, _lrc1);
  bd.setUint16(2, command, Endian.big);
  bd.setUint16(4, 0, Endian.big);
  bd.setUint16(6, len, Endian.big);
  frame[8] = chameleonLrc(frame.sublist(2, 8));
  if (len > 0) {
    frame.setRange(9, 9 + len, payload);
  }
  frame[9 + len] = chameleonLrc(frame.sublist(0, 9 + len));
  return frame;
}

class ChameleonFrame {
  const ChameleonFrame({
    required this.command,
    required this.status,
    required this.data,
  });

  final int command;
  final int status;
  final Uint8List data;

  bool get isOk =>
      status == ChameleonStatus.hfTagOk || status == ChameleonStatus.success;
}

/// Incremental parser — BLE notifications may split frames arbitrarily.
class ChameleonFrameDecoder {
  final _buffer = <int>[];

  void addBytes(List<int> bytes) => _buffer.addAll(bytes);

  ChameleonFrame? tryTakeFrame() {
    while (_buffer.length >= 10) {
      if (_buffer[0] != _sof || _buffer[1] != _lrc1) {
        _buffer.removeAt(0);
        continue;
      }

      final len = (_buffer[6] << 8) | _buffer[7];
      final total = 10 + len;
      if (_buffer.length < total) return null;

      final frameBytes = Uint8List.fromList(_buffer.sublist(0, total));
      _buffer.removeRange(0, total);

      final lrc2 = chameleonLrc(frameBytes.sublist(2, 8));
      if (frameBytes[8] != lrc2) continue;

      final lrc3 = chameleonLrc(frameBytes.sublist(0, total - 1));
      if (frameBytes[total - 1] != lrc3) continue;

      final bd = ByteData.sublistView(frameBytes);
      final command = bd.getUint16(2, Endian.big);
      final status = bd.getUint16(4, Endian.big);
      final data = frameBytes.sublist(9, 9 + len);

      return ChameleonFrame(command: command, status: status, data: data);
    }
    return null;
  }

  void clear() => _buffer.clear();
}

String formatUidFromBytes(List<int> uid) {
  return uid.map((b) => b.toRadixString(16).padLeft(2, '0')).join(':').toUpperCase();
}

int sectorCountForSak(int sak) {
  if (sak == 0x18) return 40;
  if (sak == 0x08 || sak == 0x09) return 16;
  return 16;
}

int firstBlockOfSector(int sector) {
  if (sector < 32) return sector * 4;
  return 128 + (sector - 32) * 16;
}

int blocksInSector(int sector) {
  if (sector < 32) return 4;
  return 16;
}
