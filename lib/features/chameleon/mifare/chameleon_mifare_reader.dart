import 'dart:typed_data';

import '../../scan/application/handlers/mifare_classic_handler.dart';
import '../../scan/domain/nfc_models.dart';
import '../protocol/chameleon_client.dart';
import '../protocol/chameleon_frame.dart';

class Hf14aScanResult {
  const Hf14aScanResult({
    required this.uid,
    required this.atqa,
    required this.sak,
  });

  final List<int> uid;
  final List<int> atqa;
  final int sak;
}

class ChameleonMifareReader {
  ChameleonMifareReader(this._client);

  final ChameleonClient _client;

  Future<void> enterReaderMode() async {
    final resp = await _client.send(ChameleonCommand.changeDeviceMode, [0x01]);
    if (!resp.isOk) {
      throw StateError('Failed to enter reader mode (${resp.status})');
    }
  }

  Future<void> enterEmulatorMode() async {
    try {
      await _client.send(ChameleonCommand.changeDeviceMode, [0x00]);
    } catch (_) {}
  }

  Future<Hf14aScanResult> scanTag() async {
    final resp = await _client.send(ChameleonCommand.hf14aScan);
    if (resp.status == ChameleonStatus.hfTagNo || resp.data.isEmpty) {
      throw StateError('no_tag_on_chameleon');
    }
    if (!resp.isOk) {
      throw StateError('HF14A scan failed (${resp.status})');
    }

    final data = resp.data;
    if (data.length < 5) throw StateError('Invalid HF14A scan payload');

    final uidLen = data[0];
    if (data.length < 1 + uidLen + 3) throw StateError('Truncated HF14A scan');

    final uid = data.sublist(1, 1 + uidLen);
    final atqa = data.sublist(1 + uidLen, 1 + uidLen + 2);
    final sak = data[1 + uidLen + 2];

    return Hf14aScanResult(uid: uid, atqa: atqa, sak: sak);
  }

  Future<bool> detectMifareClassic() async {
    final resp = await _client.send(ChameleonCommand.mf1DetectSupport);
    return resp.isOk && resp.data.isNotEmpty && resp.data[0] == 1;
  }

  Future<NfcTagSnapshot> dumpClassic({
    required List<List<int>> keyDictionary,
    void Function(String phase)? onProgress,
  }) async {
    onProgress?.call('reader_mode');
    await enterReaderMode();

    onProgress?.call('scanning');
    final scan = await scanTag();
    final uid = formatUidFromBytes(scan.uid);

    onProgress?.call('detecting');
    final isClassic = await detectMifareClassic();
    if (!isClassic) {
      throw StateError('not_mifare_classic');
    }

    final keys = keyDictionary.isEmpty
        ? MifareClassicHandler.defaultKeys
        : keyDictionary;

    final sectorCount = sectorCountForSak(scan.sak);
    final sectorDumps = <SectorDump>[];

    onProgress?.call('dumping');
    for (var sector = 0; sector < sectorCount; sector++) {
      final firstBlock = firstBlockOfSector(sector);
      final blockCount = blocksInSector(sector);
      final blocks = <int, List<int>>{};
      Uint8List? sectorKey;
      var keyType = MifareKeyType.keyA;

      for (final key in keys) {
        final auth = await _client.send(
          ChameleonCommand.mf1AuthOneKeyBlock,
          [MifareKeyType.keyA, firstBlock, ...key],
        );
        if (auth.isOk) {
          sectorKey = Uint8List.fromList(key);
          keyType = MifareKeyType.keyA;
          break;
        }
        final authB = await _client.send(
          ChameleonCommand.mf1AuthOneKeyBlock,
          [MifareKeyType.keyB, firstBlock, ...key],
        );
        if (authB.isOk) {
          sectorKey = Uint8List.fromList(key);
          keyType = MifareKeyType.keyB;
          break;
        }
      }

      if (sectorKey != null) {
        for (var i = 0; i < blockCount; i++) {
          final blockIndex = firstBlock + i;
          try {
            final read = await _client.send(
              ChameleonCommand.mf1ReadOneBlock,
              [keyType, blockIndex, ...sectorKey],
            );
            if (read.isOk && read.data.length >= 16) {
              blocks[blockIndex] = read.data.sublist(0, 16);
            }
          } catch (_) {}
        }
      }

      sectorDumps.add(
        SectorDump(
          index: sector,
          authenticated: sectorKey != null,
          blocks: blocks,
        ),
      );
    }

    return NfcTagSnapshot(
      id: '$uid-chameleon-${DateTime.now().millisecondsSinceEpoch}',
      scannedAt: DateTime.now(),
      uid: uid,
      technologies: const ['MifareClassic', 'ChameleonUltra', 'HF14A'],
      techDetails: {
        'atqa': scan.atqa.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase(),
        'sak': scan.sak.toRadixString(16).padLeft(2, '0'),
        'sectorCount': sectorCount.toString(),
        'source': 'chameleon_ultra',
      },
      tagTypeHint: 'MIFARE Classic (Chameleon Ultra)',
      sectorDumps: sectorDumps,
    );
  }
}
