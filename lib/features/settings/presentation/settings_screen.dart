import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../../chameleon/application/chameleon_providers.dart';
import '../../chameleon/presentation/chameleon_connect_panel.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = ref.watch(themeModeProvider);
    final expertMode = ref.watch(expertModeProvider);
    final keyCount = ref.watch(keyDictionaryProvider).length;
    final advancedHardware = ref.watch(advancedHardwareProvider);
    final scanSource = ref.watch(scanSourceProvider);

    return NfcScaffold(
      title: l10n.settingsTitle,
      body: NfcContentConstraint(
        child: ListView(
          padding: const EdgeInsets.all(NfcSpacingTokens.md),
          children: [
            NfcSectionHeader(title: l10n.settingsTheme),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.system, label: Text(l10n.settingsThemeSystem)),
                ButtonSegment(value: ThemeMode.light, label: Text(l10n.settingsThemeLight)),
                ButtonSegment(value: ThemeMode.dark, label: Text(l10n.settingsThemeDark)),
              ],
              selected: {themeMode},
              onSelectionChanged: (value) {
                ref.read(themeModeProvider.notifier).set(value.first);
              },
            ),
            NfcSectionHeader(title: l10n.settingsExpertMode),
            SwitchListTile(
              title: Text(l10n.settingsExpertMode),
              subtitle: Text(l10n.settingsExpertModeHint),
              value: expertMode,
              onChanged: (v) => ref.read(expertModeProvider.notifier).set(v),
            ),
            if (expertMode) ...[
              ListTile(
                title: Text(l10n.settingsKeyDictionary),
                subtitle: Text(l10n.settingsKeyDictionaryHint),
              ),
              ListTile(
                title: Text(l10n.settingsImportKeys),
                subtitle: Text(l10n.settingsKeysLoaded(keyCount)),
                trailing: const Icon(Icons.upload_file),
                onTap: () => _importKeys(context, ref, l10n),
              ),
            ],
            NfcSectionHeader(title: l10n.settingsAdvanced),
            SwitchListTile(
              title: Text(l10n.settingsAdvancedHardware),
              subtitle: Text(l10n.settingsAdvancedHardwareHint),
              value: advancedHardware,
              onChanged: (v) => ref.read(advancedHardwareProvider.notifier).set(v),
            ),
            if (advancedHardware) ...[
              NfcSectionHeader(title: l10n.settingsExternalReader),
              SegmentedButton<ScanSource>(
                segments: [
                  ButtonSegment(
                    value: ScanSource.phoneNfc,
                    label: Text(l10n.scanSourcePhone),
                    icon: const Icon(Icons.nfc),
                  ),
                  ButtonSegment(
                    value: ScanSource.chameleonUltra,
                    label: Text(l10n.scanSourceChameleon),
                    icon: const Icon(Icons.bluetooth),
                  ),
                ],
                selected: {scanSource},
                onSelectionChanged: (value) {
                  ref.read(scanSourceProvider.notifier).set(value.first);
                },
              ),
              const SizedBox(height: NfcSpacingTokens.md),
              const ChameleonConnectPanel(),
            ],
            NfcSectionHeader(title: l10n.settingsAbout),
            ListTile(
              title: Text(l10n.settingsPlatformLimits),
              subtitle: Text(l10n.platformMatrixAndroid),
              isThreeLine: true,
            ),
            ListTile(
              title: const SizedBox.shrink(),
              subtitle: Text(l10n.platformMatrixIos),
            ),
            ListTile(
              title: Text(l10n.clearHistory),
              trailing: const Icon(Icons.delete_sweep),
              onTap: () => _confirmClearHistory(context, ref, l10n),
            ),
            ListTile(
              title: Text(l10n.settingsLicenses),
              trailing: const Icon(Icons.article_outlined),
              onTap: () => showLicensePage(context: context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _importKeys(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsImportKeys),
        content: TextField(
          controller: controller,
          maxLines: 8,
          decoration: InputDecoration(hintText: l10n.settingsKeyDictionaryHint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (result == null) return;

    final keys = result
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map(_parseKey)
        .whereType<List<int>>()
        .toList();

    await ref.read(keyDictionaryProvider.notifier).setKeys(keys);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsKeysLoaded(keys.length))),
      );
    }
  }

  List<int>? _parseKey(String line) {
    final cleaned = line.replaceAll(RegExp(r'[^0-9A-Fa-f]'), '');
    if (cleaned.length != 12) return null;
    final bytes = <int>[];
    for (var i = 0; i < 12; i += 2) {
      bytes.add(int.parse(cleaned.substring(i, i + 2), radix: 16));
    }
    return bytes;
  }

  Future<void> _confirmClearHistory(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearHistory),
        content: Text(l10n.clearHistoryConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.confirm)),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(appDatabaseProvider).clearAll();
      ref.invalidate(scanHistoryProvider);
    }
  }
}
