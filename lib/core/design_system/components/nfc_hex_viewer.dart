import 'package:flutter/material.dart';

import '../tokens/nfc_color_tokens.dart';
import '../tokens/nfc_radius_tokens.dart';
import '../tokens/nfc_spacing_tokens.dart';

class NfcHexViewer extends StatelessWidget {
  const NfcHexViewer({
    super.key,
    required this.bytes,
    this.bytesPerRow = 16,
  });

  final List<int> bytes;
  final int bytesPerRow;

  @override
  Widget build(BuildContext context) {
    if (bytes.isEmpty) {
      return const SizedBox.shrink();
    }

    final scheme = Theme.of(context).colorScheme;
    final mono = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          height: 1.4,
        );

    final rows = <Widget>[];
    for (var i = 0; i < bytes.length; i += bytesPerRow) {
      final end = (i + bytesPerRow).clamp(0, bytes.length);
      final chunk = bytes.sublist(i, end);
      final hex = chunk
          .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
          .join(' ');
      final ascii = chunk
          .map((b) => b >= 32 && b < 127 ? String.fromCharCode(b) : '.')
          .join();

      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: NfcSpacingTokens.xxs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 48,
                child: Text(
                  i.toRadixString(16).padLeft(4, '0').toUpperCase(),
                  style: mono?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  hex.padRight(bytesPerRow * 3),
                  style: mono?.copyWith(color: NfcColorTokens.hexHighlight),
                ),
              ),
              Expanded(
                child: Text(
                  ascii,
                  style: mono?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(NfcSpacingTokens.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(NfcRadiusTokens.md),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rows,
        ),
      ),
    );
  }
}
