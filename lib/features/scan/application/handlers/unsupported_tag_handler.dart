import 'package:nfc_manager/nfc_manager.dart';

import '../../domain/nfc_models.dart';
import '../tag_handler_registry.dart';

class UnsupportedTagHandler implements TagHandler {
  @override
  String get id => 'unsupported';

  @override
  bool supports(NfcTag tag, TagHandlerContext ctx) => true;

  @override
  Future<NfcTagSnapshot> handle(
    NfcTag tag,
    NfcTagSnapshot snapshot,
    TagHandlerContext ctx,
  ) async {
    final warnings = List<String>.from(snapshot.warnings);

    if (ctx.isIos &&
        snapshot.technologies.isEmpty &&
        snapshot.ndefRecords.isEmpty) {
      warnings.add('mifare_classic_ios_limit');
    }

    if (snapshot.technologies.isEmpty) {
      warnings.add('unsupported_tag');
    }

    return snapshot.copyWith(warnings: warnings);
  }
}
