import 'package:flutter/material.dart';

import '../tokens/nfc_spacing_tokens.dart';

class NfcSectionHeader extends StatelessWidget {
  const NfcSectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: NfcSpacingTokens.lg, bottom: NfcSpacingTokens.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
