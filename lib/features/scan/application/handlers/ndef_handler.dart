import 'dart:convert';
import 'dart:typed_data';

import 'package:ndef/ndef.dart' as ndef_lib;
import 'package:ndef/record.dart' as ndef_record;
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/ndef_record.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';

import '../../domain/nfc_models.dart';
import '../tag_handler_registry.dart';

class NdefHandler implements TagHandler {
  @override
  String get id => 'ndef';

  @override
  bool supports(NfcTag tag, TagHandlerContext ctx) => Ndef.from(tag) != null;

  @override
  Future<NfcTagSnapshot> handle(
    NfcTag tag,
    NfcTagSnapshot snapshot,
    TagHandlerContext ctx,
  ) async {
    final ndef = Ndef.from(tag);
    if (ndef == null) return snapshot;

    final message = await ndef.read() ?? ndef.cachedMessage;
    if (message == null) return snapshot;

    final records = <NdefRecordView>[];
    final rawBytes = <int>[];

    for (final record in message.records) {
      rawBytes.addAll(record.type);
      rawBytes.addAll(record.payload);
      records.add(_decodeRecord(record));
    }

    return snapshot.copyWith(
      ndefRecords: records,
      rawNdefBytes: rawBytes,
    );
  }

  NdefRecordView _decodeRecord(NdefRecord record) {
    try {
      final tnf = ndef_record.TypeNameFormat.values[record.typeNameFormat.index];
      final decoded = ndef_lib.decodePartialNdefMessage(
        tnf,
        record.type,
        record.payload,
        id: record.identifier.isEmpty ? null : record.identifier,
      );
      if (decoded is ndef_lib.UriRecord) {
        return NdefRecordView(
          kind: NdefRecordKind.uri,
          displayValue: decoded.uri.toString(),
          rawPayload: record.payload.toList(),
        );
      }
      if (decoded is ndef_lib.TextRecord) {
        return NdefRecordView(
          kind: NdefRecordKind.text,
          displayValue: decoded.text ?? '',
          languageCode: decoded.language ?? 'en',
          rawPayload: record.payload.toList(),
        );
      }
      if (decoded is ndef_lib.MimeRecord) {
        return NdefRecordView(
          kind: NdefRecordKind.mime,
          displayValue: base64Encode(decoded.payload ?? Uint8List(0)),
          mimeType: decoded.decodedType,
          rawPayload: record.payload.toList(),
        );
      }
    } catch (_) {}

    return NdefRecordView(
      kind: NdefRecordKind.unknown,
      displayValue: _bytesToHex(record.payload),
      rawPayload: record.payload.toList(),
    );
  }

  String _bytesToHex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ').toUpperCase();
}
