import 'dart:convert';

import 'package:share_plus/share_plus.dart';

import '../domain/nfc_models.dart';

class ScanExportService {
  String toJson(NfcTagSnapshot snapshot) {
    return const JsonEncoder.withIndent('  ').convert(snapshot.toJson());
  }

  String toHexDump(NfcTagSnapshot snapshot) {
    final buffer = StringBuffer()
      ..writeln('UID: ${snapshot.uid}')
      ..writeln('Type: ${snapshot.tagTypeHint ?? 'unknown'}')
      ..writeln('Technologies: ${snapshot.technologies.join(', ')}')
      ..writeln();

    if (snapshot.rawNdefBytes.isNotEmpty) {
      buffer.writeln('NDEF:');
      buffer.writeln(_formatHex(snapshot.rawNdefBytes));
      buffer.writeln();
    }

    for (final sector in snapshot.sectorDumps) {
      buffer.writeln('Sector ${sector.index} [${sector.authenticated ? 'OK' : 'LOCKED'}]');
      for (final entry in sector.blocks.entries) {
        buffer.writeln('  Block ${entry.key}: ${_formatHex(entry.value)}');
      }
    }

    return buffer.toString();
  }

  Future<void> shareJson(NfcTagSnapshot snapshot) async {
    await SharePlus.instance.share(
      ShareParams(text: toJson(snapshot), subject: 'NFC Scan ${snapshot.uid}'),
    );
  }

  Future<void> shareHex(NfcTagSnapshot snapshot) async {
    await SharePlus.instance.share(
      ShareParams(text: toHexDump(snapshot), subject: 'NFC Hex ${snapshot.uid}'),
    );
  }

  String _formatHex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ').toUpperCase();
}
