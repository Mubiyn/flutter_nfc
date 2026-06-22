abstract final class NfcBreakpointTokens {
  static const double compact = 0;
  static const double medium = 600;
  static const double expanded = 840;
}

enum NfcLayoutWidth {
  compact,
  medium,
  expanded,
}

NfcLayoutWidth nfcLayoutWidthFor(double width) {
  if (width >= NfcBreakpointTokens.expanded) return NfcLayoutWidth.expanded;
  if (width >= NfcBreakpointTokens.medium) return NfcLayoutWidth.medium;
  return NfcLayoutWidth.compact;
}
