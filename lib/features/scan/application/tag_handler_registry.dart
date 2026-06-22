import 'package:flutter/foundation.dart';
import 'package:nfc_manager/nfc_manager.dart';

import '../domain/nfc_models.dart';
import 'handlers/ndef_handler.dart';
import 'handlers/tech_metadata_handler.dart';
import 'handlers/mifare_classic_handler.dart';
import 'handlers/unsupported_tag_handler.dart';
import 'nfc_manager_scanner_service.dart';

class TagHandlerContext {
  const TagHandlerContext({
    required this.expertMode,
    required this.keyDictionary,
    required this.isAndroid,
    required this.isIos,
  });

  final bool expertMode;
  final List<List<int>> keyDictionary;
  final bool isAndroid;
  final bool isIos;
}

class TagHandlerRegistry {
  TagHandlerRegistry({
    List<TagHandler>? handlers,
  }) : _handlers = handlers ??
            [
              TechMetadataHandler(),
              NdefHandler(),
              MifareClassicHandler(),
              UnsupportedTagHandler(),
            ];

  final List<TagHandler> _handlers;

  Future<NfcTagSnapshot> processTag({
    required NfcTag tag,
    required bool expertMode,
    required List<List<int>> keyDictionary,
  }) async {
    final uidBytes = extractUid(tag);
    final uid = uidBytes.isEmpty ? 'unknown' : formatUid(uidBytes);
    final technologies = detectTechnologies(tag);

    var snapshot = NfcTagSnapshot(
      id: '$uid-${DateTime.now().millisecondsSinceEpoch}',
      scannedAt: DateTime.now(),
      uid: uid,
      technologies: technologies,
    );

    final ctx = TagHandlerContext(
      expertMode: expertMode,
      keyDictionary: keyDictionary,
      isAndroid: defaultTargetPlatform == TargetPlatform.android,
      isIos: defaultTargetPlatform == TargetPlatform.iOS,
    );

    for (final handler in _handlers) {
      if (handler.supports(tag, ctx)) {
        snapshot = await handler.handle(tag, snapshot, ctx);
      }
    }

    return snapshot;
  }
}

abstract interface class TagHandler {
  String get id;
  bool supports(NfcTag tag, TagHandlerContext ctx);
  Future<NfcTagSnapshot> handle(
    NfcTag tag,
    NfcTagSnapshot snapshot,
    TagHandlerContext ctx,
  );
}
