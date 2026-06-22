import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';
import 'package:nfc_manager/nfc_manager_ios.dart';

import '../../domain/nfc_models.dart';
import '../tag_handler_registry.dart';

class TechMetadataHandler implements TagHandler {
  @override
  String get id => 'tech_metadata';

  @override
  bool supports(NfcTag tag, TagHandlerContext ctx) => true;

  @override
  Future<NfcTagSnapshot> handle(
    NfcTag tag,
    NfcTagSnapshot snapshot,
    TagHandlerContext ctx,
  ) async {
    final details = Map<String, String>.from(snapshot.techDetails);
    String? tagTypeHint = snapshot.tagTypeHint;

    if (ctx.isAndroid) {
      final nfcA = NfcAAndroid.from(tag);
      if (nfcA != null) {
        details['atqa'] = _bytesToHex(nfcA.atqa);
        details['sak'] = nfcA.sak.toRadixString(16).padLeft(2, '0');
        tagTypeHint ??= _guessTagTypeFromSak(nfcA.sak);
      }
      final mifareClassic = MifareClassicAndroid.from(tag);
      if (mifareClassic != null) {
        details['mifareType'] = mifareClassic.type.name;
        details['sectorCount'] = mifareClassic.sectorCount.toString();
        details['blockCount'] = mifareClassic.blockCount.toString();
        tagTypeHint = 'MIFARE Classic';
      }
      final ultralight = MifareUltralightAndroid.from(tag);
      if (ultralight != null) {
        details['ultralightType'] = ultralight.type.name;
        tagTypeHint ??= 'MIFARE Ultralight';
      }
    }

    if (ctx.isIos) {
      final mifare = MiFareIos.from(tag);
      if (mifare != null) {
        details['mifareFamily'] = mifare.mifareFamily.name;
        tagTypeHint ??= 'MiFare ${mifare.mifareFamily.name}';
      }
    }

    return snapshot.copyWith(
      techDetails: details,
      tagTypeHint: tagTypeHint,
    );
  }

  String _bytesToHex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join().toUpperCase();

  String? _guessTagTypeFromSak(int sak) {
    return switch (sak) {
      0x00 => 'MIFARE Ultralight / NTAG',
      0x08 => 'MIFARE Classic 1K',
      0x18 => 'MIFARE Classic 4K',
      0x20 => 'MIFARE DESFire',
      _ => null,
    };
  }
}
