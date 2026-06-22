import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/platform/nfc_native_channel.dart';
import '../../../core/platform/platform_capabilities.dart';
import '../../../l10n/app_localizations.dart';
import '../../chameleon/application/chameleon_providers.dart';
import '../domain/nfc_models.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  NfcTagSnapshot? _lastSnapshot;
  int? _lastRecordId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final session = ref.watch(scanSessionProvider);
    final advancedHardware = ref.watch(advancedHardwareProvider);
    final scanSource = ref.watch(scanSourceProvider);
    final chameleon = ref.watch(chameleonConnectionProvider);
    final isChameleon = advancedHardware && scanSource == ScanSource.chameleonUltra;
    final isListening = session.kind == ScanSessionStateKind.listening ||
        session.kind == ScanSessionStateKind.reading;

    return NfcScaffold(
      title: l10n.scanTitle,
      body: NfcContentConstraint(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final layout = nfcLayoutWidthFor(constraints.maxWidth);
            final insets = NfcInsets.horizontalFor(constraints.maxWidth);

            if (layout == NfcLayoutWidth.expanded && _lastSnapshot != null) {
              return Padding(
                padding: insets,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _scanColumn(l10n, scheme, session, isListening, isChameleon, chameleon)),
                    const SizedBox(width: NfcSpacingTokens.lg),
                    Expanded(child: _lastScanPreview(l10n)),
                  ],
                ),
              );
            }

            return Padding(
              padding: insets,
              child: _scanColumn(l10n, scheme, session, isListening, isChameleon, chameleon),
            );
          },
        ),
      ),
    );
  }

  Widget _scanColumn(
    AppLocalizations l10n,
    ColorScheme scheme,
    ScanSessionState session,
    bool isListening,
    bool isChameleon,
    ChameleonConnectionState chameleon,
  ) {
    return Column(
      children: [
        const SizedBox(height: NfcSpacingTokens.lg),
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: NfcScanFrame(isListening: isListening),
            ),
          ),
        ),
        _statusChip(l10n, session, scheme),
        const SizedBox(height: NfcSpacingTokens.md),
        if (isChameleon) ...[
          if (!chameleon.isConnected)
            Padding(
              padding: const EdgeInsets.only(bottom: NfcSpacingTokens.sm),
              child: Text(
                l10n.chameleonNotConnectedError,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: NfcColorTokens.warning),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: NfcSpacingTokens.sm),
              child: Text(
                l10n.chameleonPlaceTag,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ),
        ] else if (!isMobileNfcPlatform)
          Padding(
            padding: const EdgeInsets.only(bottom: NfcSpacingTokens.sm),
            child: Text(
              l10n.demoMode,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
        NfcButton(
          label: isListening ? l10n.scanStop : l10n.scanStart,
          icon: isChameleon ? Icons.bluetooth : Icons.nfc,
          expanded: true,
          onPressed: isListening
              ? _stopScan
              : (isChameleon && !chameleon.isConnected ? null : _startScan),
        ).animate().fadeIn(duration: NfcMotionTokens.normal),
        if (_lastSnapshot != null && _lastRecordId != null) ...[
          const SizedBox(height: NfcSpacingTokens.sm),
          NfcButton(
            label: l10n.viewDetails,
            filled: false,
            expanded: true,
            onPressed: () => context.push('/tag/$_lastRecordId'),
          ),
        ],
        const SizedBox(height: NfcSpacingTokens.lg),
      ],
    );
  }

  Widget _lastScanPreview(AppLocalizations l10n) {
    final snapshot = _lastSnapshot!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(NfcSpacingTokens.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.lastScan,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: NfcSpacingTokens.md),
            Text(snapshot.uid, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: NfcSpacingTokens.sm),
            Text(snapshot.tagTypeHint ?? snapshot.technologies.join(', ')),
            if (snapshot.ndefRecords.isNotEmpty) ...[
              const SizedBox(height: NfcSpacingTokens.md),
              Text(snapshot.ndefRecords.first.displayValue),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusChip(
    AppLocalizations l10n,
    ScanSessionState session,
    ColorScheme scheme,
  ) {
    final (label, color, icon) = switch (session.kind) {
      ScanSessionStateKind.idle => (l10n.statusIdle, scheme.onSurfaceVariant, Icons.pause_circle_outline),
      ScanSessionStateKind.listening => (l10n.statusListening, NfcColorTokens.primary, Icons.sensors),
      ScanSessionStateKind.reading => (l10n.statusReading, NfcColorTokens.warning, Icons.downloading),
      ScanSessionStateKind.success => (l10n.statusSuccess, NfcColorTokens.success, Icons.check_circle_outline),
      ScanSessionStateKind.error => (
          _localizedError(l10n, session.message),
          NfcColorTokens.error,
          Icons.error_outline,
        ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NfcSpacingTokens.md),
      child: NfcStatusChip(label: label, color: color, icon: icon),
    ).animate(key: ValueKey(session.kind)).fadeIn(duration: NfcMotionTokens.fast);
  }

  String _localizedError(AppLocalizations l10n, String? code) {
    return switch (code) {
      'chameleon_not_connected' => l10n.chameleonNotConnectedError,
      'no_tag_on_chameleon' => l10n.errorNoTagOnChameleon,
      'not_mifare_classic' => l10n.errorNotMifareClassic,
      _ => l10n.statusError,
    };
  }

  Future<void> _startScan() async {
    ref.read(scanSessionProvider.notifier).reset();
    await NfcNativeChannel.lightHaptic();
    final snapshot = await ref.read(scanSessionProvider.notifier).scan();
    if (snapshot != null && mounted) {
      final id = await ref.read(appDatabaseProvider).insertScan(snapshot);
      await NfcNativeChannel.successHaptic();
      setState(() {
        _lastSnapshot = snapshot;
        _lastRecordId = id;
      });
    }
  }

  Future<void> _stopScan() async {
    await ref.read(nfcScannerServiceProvider).stopSession();
    ref.read(scanSessionProvider.notifier).reset();
  }
}
