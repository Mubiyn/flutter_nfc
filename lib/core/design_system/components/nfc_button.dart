import 'package:flutter/material.dart';

import '../tokens/nfc_radius_tokens.dart';
import '../tokens/nfc_size_tokens.dart';
import '../tokens/nfc_spacing_tokens.dart';

class NfcButton extends StatelessWidget {
  const NfcButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.filled = true,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool filled;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final child = icon != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: NfcSizeTokens.iconMd),
              const SizedBox(width: NfcSpacingTokens.xs),
              Text(label),
            ],
          )
        : Text(label);

    final button = filled
        ? FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              minimumSize: const Size(NfcSizeTokens.minTouchTarget, NfcSizeTokens.minTouchTarget),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NfcRadiusTokens.md),
              ),
            ),
            child: child,
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(NfcSizeTokens.minTouchTarget, NfcSizeTokens.minTouchTarget),
              foregroundColor: scheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(NfcRadiusTokens.md),
              ),
            ),
            child: child,
          );

    if (expanded) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}
