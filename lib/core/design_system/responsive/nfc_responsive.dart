import 'package:flutter/material.dart';

import '../tokens/nfc_breakpoint_tokens.dart';
import '../tokens/nfc_size_tokens.dart';
import '../tokens/nfc_spacing_tokens.dart';

class NfcContentConstraint extends StatelessWidget {
  const NfcContentConstraint({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: NfcSizeTokens.contentMaxWidth),
        child: child,
      ),
    );
  }
}

class NfcResponsiveLayout extends StatelessWidget {
  const NfcResponsiveLayout({
    super.key,
    required this.compact,
    this.medium,
    this.expanded,
  });

  final Widget compact;
  final Widget? medium;
  final Widget? expanded;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = nfcLayoutWidthFor(constraints.maxWidth);
        return switch (layout) {
          NfcLayoutWidth.expanded => expanded ?? medium ?? compact,
          NfcLayoutWidth.medium => medium ?? compact,
          NfcLayoutWidth.compact => compact,
        };
      },
    );
  }
}

class NfcGap extends StatelessWidget {
  const NfcGap(this.size, {super.key});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
      );
}

class NfcInsets {
  static EdgeInsets horizontalFor(double width) {
    final layout = nfcLayoutWidthFor(width);
    final horizontal = switch (layout) {
      NfcLayoutWidth.expanded => NfcSpacingTokens.xl,
      NfcLayoutWidth.medium => NfcSpacingTokens.lg,
      NfcLayoutWidth.compact => NfcSpacingTokens.md,
    };
    return EdgeInsets.symmetric(horizontal: horizontal);
  }
}
