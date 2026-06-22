import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/providers.dart';
import '../../../core/design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/nfc_models.dart';

class TagDetailScreen extends ConsumerWidget {
  const TagDetailScreen({super.key, this.recordId, this.snapshot});

  final int? recordId;
  final NfcTagSnapshot? snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final expertMode = ref.watch(expertModeProvider);

    if (snapshot != null) {
      return _TagDetailBody(snapshot: snapshot!, expertMode: expertMode);
    }

    return FutureBuilder<NfcTagSnapshot?>(
      future: recordId != null
          ? ref.read(appDatabaseProvider).scanById(recordId!)
          : Future.value(null),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return NfcScaffold(
            title: l10n.tagDetailTitle,
            showBack: true,
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final data = snap.data;
        if (data == null) {
          return NfcScaffold(
            title: l10n.tagDetailTitle,
            showBack: true,
            body: NfcEmptyState(title: l10n.historyEmpty),
          );
        }
        return _TagDetailBody(snapshot: data, expertMode: expertMode);
      },
    );
  }
}

class _TagDetailBody extends ConsumerWidget {
  const _TagDetailBody({required this.snapshot, required this.expertMode});

  final NfcTagSnapshot snapshot;
  final bool expertMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final export = ref.read(scanExportServiceProvider);

    return NfcScaffold(
      title: l10n.tagDetailTitle,
      showBack: true,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => export.shareJson(snapshot),
        icon: const Icon(Icons.share),
        label: Text(l10n.share),
      ),
      body: NfcContentConstraint(
        child: ListView(
          padding: const EdgeInsets.all(NfcSpacingTokens.md),
          children: [
            _heroCard(context, scheme),
            if (snapshot.warnings.isNotEmpty) ...[
              const SizedBox(height: NfcSpacingTokens.md),
              ...snapshot.warnings.map((w) => _warningCard(context, w, l10n)),
            ],
            NfcSectionHeader(title: l10n.sectionOverview),
            _infoTile(l10n.labelUid, snapshot.uid, context, l10n),
            if (snapshot.tagTypeHint != null)
              _infoTile(l10n.labelTagType, snapshot.tagTypeHint!, context, l10n),
            _infoTile(
              l10n.labelTechnologies,
              snapshot.technologies.join(', '),
              context,
              l10n,
            ),
            ...snapshot.techDetails.entries.map(
              (e) => _infoTile(e.key.toUpperCase(), e.value, context, l10n),
            ),
            NfcSectionHeader(title: l10n.sectionNdef),
            if (snapshot.ndefRecords.isEmpty)
              Text(
                l10n.noNdefRecords,
                style: TextStyle(color: scheme.onSurfaceVariant),
              )
            else
              ...snapshot.ndefRecords.map((r) => _ndefCard(context, r, l10n)),
            if (expertMode && snapshot.rawNdefBytes.isNotEmpty) ...[
              NfcSectionHeader(title: l10n.expertHexTitle),
              NfcHexViewer(bytes: snapshot.rawNdefBytes),
            ],
            if (snapshot.sectorDumps.isNotEmpty) ...[
              NfcSectionHeader(title: l10n.sectionSectors),
              ...snapshot.sectorDumps.map((s) => _sectorCard(context, s, l10n)),
            ],
            const SizedBox(height: NfcSpacingTokens.xxl),
          ],
        ),
      ),
    ).animate().fadeIn(duration: NfcMotionTokens.normal);
  }

  Widget _heroCard(BuildContext context, ColorScheme scheme) {
    final asset = _tagIconAsset();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(NfcSpacingTokens.lg),
        child: Row(
          children: [
            SvgPicture.asset(
              asset,
              width: NfcSizeTokens.iconLg,
              height: NfcSizeTokens.iconLg,
              colorFilter: ColorFilter.mode(scheme.primary, BlendMode.srcIn),
            ),
            const SizedBox(width: NfcSpacingTokens.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    snapshot.tagTypeHint ?? 'NFC Tag',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    snapshot.uid,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFamily: 'monospace',
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _tagIconAsset() {
    final techs = snapshot.technologies.map((t) => t.toLowerCase()).join(' ');
    if (techs.contains('felica')) return NfcAssets.tagFelica;
    if (techs.contains('15693') || techs.contains('nfcv')) {
      return NfcAssets.tagIso15693;
    }
    return NfcAssets.tagIso14443;
  }

  Widget _warningCard(BuildContext context, String code, AppLocalizations l10n) {
    final message = switch (code) {
      'mifare_classic_ios_limit' => l10n.mifareClassicIosLimit,
      'unsupported_tag' => l10n.unsupportedTag,
      _ => code,
    };
    return Card(
      color: NfcColorTokens.warning.withValues(alpha: 0.12),
      child: ListTile(
        leading: const Icon(Icons.info_outline, color: NfcColorTokens.warning),
        title: Text(message),
      ),
    );
  }

  Widget _infoTile(
    String label,
    String value,
    BuildContext context,
    AppLocalizations l10n,
  ) {
    return ListTile(
      title: Text(label),
      subtitle: SelectableText(value),
      trailing: IconButton(
        icon: const Icon(Icons.copy),
        tooltip: l10n.copy,
        onPressed: () {
          Clipboard.setData(ClipboardData(text: value));
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.copied)));
        },
      ),
    );
  }

  Widget _ndefCard(BuildContext context, NdefRecordView record, AppLocalizations l10n) {
    final kindLabel = switch (record.kind) {
      NdefRecordKind.text => l10n.ndefTypeText,
      NdefRecordKind.uri => l10n.ndefTypeUri,
      NdefRecordKind.mime => l10n.ndefTypeMime,
      NdefRecordKind.unknown => l10n.ndefTypeUnknown,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: NfcSpacingTokens.sm),
      child: ListTile(
        title: Text(kindLabel),
        subtitle: SelectableText(record.displayValue),
        trailing: record.kind == NdefRecordKind.uri
            ? IconButton(
                icon: const Icon(Icons.open_in_new),
                tooltip: l10n.openUrl,
                onPressed: () => launchUrl(Uri.parse(record.displayValue)),
              )
            : IconButton(
                icon: const Icon(Icons.copy),
                tooltip: l10n.copy,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: record.displayValue));
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l10n.copied)));
                },
              ),
      ),
    );
  }

  Widget _sectorCard(BuildContext context, SectorDump sector, AppLocalizations l10n) {
    return Card(
      margin: const EdgeInsets.only(bottom: NfcSpacingTokens.sm),
      child: ExpansionTile(
        title: Text(l10n.sectorIndex(sector.index)),
        subtitle: Text(
          sector.authenticated ? l10n.sectorAuthenticated : l10n.sectorLocked,
        ),
        children: sector.blocks.entries
            .map(
              (e) => Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: NfcSpacingTokens.md,
                  vertical: NfcSpacingTokens.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Block ${e.key}'),
                    NfcHexViewer(bytes: e.value),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
