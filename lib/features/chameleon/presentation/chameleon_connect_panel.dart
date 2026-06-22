import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../application/chameleon_providers.dart';
import '../transport/chameleon_ble_transport.dart';

class ChameleonConnectPanel extends ConsumerStatefulWidget {
  const ChameleonConnectPanel({super.key});

  @override
  ConsumerState<ChameleonConnectPanel> createState() =>
      _ChameleonConnectPanelState();
}

class _ChameleonConnectPanelState extends ConsumerState<ChameleonConnectPanel> {
  List<ChameleonDeviceInfo>? _devices;
  bool _scanning = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final connection = ref.watch(chameleonConnectionProvider);
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(NfcSpacingTokens.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.chameleonTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: NfcSpacingTokens.sm),
            Text(
              l10n.chameleonHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: NfcSpacingTokens.md),
            if (connection.isConnected)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.bluetooth_connected, color: NfcColorTokens.success),
                title: Text(l10n.chameleonConnected(connection.connectedDeviceName!)),
                trailing: TextButton(
                  onPressed: () => ref.read(chameleonConnectionProvider.notifier).disconnect(),
                  child: Text(l10n.chameleonDisconnect),
                ),
              )
            else ...[
              if (connection.isConnecting)
                const Center(child: CircularProgressIndicator())
              else
                NfcButton(
                  label: l10n.chameleonScanDevices,
                  icon: Icons.bluetooth_searching,
                  expanded: true,
                  onPressed: _scanning ? null : _scanForDevices,
                ),
              if (_devices != null && _devices!.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: NfcSpacingTokens.sm),
                  child: Text(
                    l10n.chameleonNoDevices,
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
              ...?_devices?.map(
                (d) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.memory),
                  title: Text(d.name),
                  subtitle: Text(d.id),
                  trailing: FilledButton(
                    onPressed: () => _connect(d),
                    child: Text(l10n.chameleonConnect),
                  ),
                ),
              ),
            ],
            if (connection.error != null) ...[
              const SizedBox(height: NfcSpacingTokens.sm),
              Text(connection.error!, style: TextStyle(color: scheme.error)),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _scanForDevices() async {
    setState(() => _scanning = true);
    try {
      final devices = await ref.read(chameleonConnectionProvider.notifier).scanDevices();
      if (mounted) setState(() => _devices = devices);
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _connect(ChameleonDeviceInfo device) async {
    await ref.read(chameleonConnectionProvider.notifier).connect(device);
    await ref.read(scanSourceProvider.notifier).set(ScanSource.chameleonUltra);
    if (mounted) setState(() => _devices = null);
  }
}
