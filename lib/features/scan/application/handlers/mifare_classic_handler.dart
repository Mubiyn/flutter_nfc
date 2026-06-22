import 'dart:typed_data';

import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';

import '../../domain/nfc_models.dart';
import '../tag_handler_registry.dart';

class MifareClassicHandler implements TagHandler {
  static const defaultKeys = [
    [0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF],
    [0xA0, 0xA1, 0xA2, 0xA3, 0xA4, 0xA5],
    [0xB0, 0xB1, 0xB2, 0xB3, 0xB4, 0xB5],
    [0x4D, 0x3A, 0x99, 0xC3, 0x51, 0xDD],
    [0x1A, 0x98, 0x2C, 0x7E, 0x45, 0x9A],
  ];

  @override
  String get id => 'mifare_classic';

  @override
  bool supports(NfcTag tag, TagHandlerContext ctx) {
    if (!ctx.expertMode || !ctx.isAndroid) return false;
    return MifareClassicAndroid.from(tag) != null;
  }

  @override
  Future<NfcTagSnapshot> handle(
    NfcTag tag,
    NfcTagSnapshot snapshot,
    TagHandlerContext ctx,
  ) async {
    final classic = MifareClassicAndroid.from(tag);
    if (classic == null) return snapshot;

    final keys = ctx.keyDictionary.isEmpty ? defaultKeys : ctx.keyDictionary;
    final dumps = <SectorDump>[];

    for (var sector = 0; sector < classic.sectorCount; sector++) {
      final blocks = <int, List<int>>{};
      var authenticated = false;

      for (final key in keys) {
        try {
          final keyBytes = Uint8List.fromList(key);
          authenticated = await classic.authenticateSectorWithKeyA(
            sectorIndex: sector,
            key: keyBytes,
          );
          if (!authenticated) {
            authenticated = await classic.authenticateSectorWithKeyB(
              sectorIndex: sector,
              key: keyBytes,
            );
          }
          if (authenticated) break;
        } catch (_) {
          continue;
        }
      }

      if (authenticated) {
        final blockIndices = _blocksForSector(sector);
        for (final blockIndex in blockIndices) {
          try {
            final data = await classic.readBlock(blockIndex: blockIndex);
            blocks[blockIndex] = data.toList();
          } catch (_) {}
        }
      }

      dumps.add(
        SectorDump(index: sector, authenticated: authenticated, blocks: blocks),
      );
    }

    return snapshot.copyWith(
      sectorDumps: dumps,
      tagTypeHint: 'MIFARE Classic',
    );
  }

  List<int> _blocksForSector(int sector) {
    if (sector < 32) {
      return List.generate(4, (i) => sector * 4 + i);
    }
    return List.generate(16, (i) => 128 + (sector - 32) * 16 + i);
  }
}
