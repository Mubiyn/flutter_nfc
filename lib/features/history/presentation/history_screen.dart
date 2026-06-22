import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../core/design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final history = ref.watch(scanHistoryProvider);

    return NfcScaffold(
      title: l10n.historyTitle,
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => NfcEmptyState(title: e.toString()),
        data: (entries) {
          if (entries.isEmpty) {
            return NfcEmptyState(
              title: l10n.historyEmpty,
              subtitle: l10n.historyEmptyHint,
              icon: Icons.history,
            );
          }

          return NfcContentConstraint(
            child: ListView.separated(
              padding: const EdgeInsets.all(NfcSpacingTokens.md),
              itemCount: entries.length,
              separatorBuilder: (_, _) => const SizedBox(height: NfcSpacingTokens.sm),
              itemBuilder: (context, index) {
                final entry = entries[index];
                final snapshot = entry.snapshot;
                return Dismissible(
                  key: ValueKey(entry.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) async {
                    await ref.read(appDatabaseProvider).deleteScan(entry.id);
                    ref.invalidate(scanHistoryProvider);
                  },
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: NfcSpacingTokens.lg),
                    color: NfcColorTokens.error,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.nfc),
                      title: Text(snapshot.uid),
                      subtitle: Text(
                        '${snapshot.tagTypeHint ?? snapshot.technologies.join(', ')}\n'
                        '${DateFormat.yMMMd().add_jm().format(snapshot.scannedAt)}',
                      ),
                      isThreeLine: true,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/history/tag/${entry.id}'),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
