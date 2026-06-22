import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/nfc_assets.dart';
import '../tokens/nfc_color_tokens.dart';
import '../tokens/nfc_motion_tokens.dart';
import '../tokens/nfc_radius_tokens.dart';
import '../tokens/nfc_size_tokens.dart';
import '../tokens/nfc_spacing_tokens.dart';

class NfcScanFrame extends StatelessWidget {
  const NfcScanFrame({super.key, required this.isListening, this.child});

  final bool isListening;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final frameColor = isListening ? NfcColorTokens.scanFrame : scheme.outline;

    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [NfcColorTokens.scanBackdropStart, NfcColorTokens.scanBackdropEnd],
              ),
              borderRadius: BorderRadius.circular(NfcRadiusTokens.xl),
            ),
          ),
          ..._corners(frameColor),
          SvgPicture.asset(
                NfcAssets.nfcPulse,
                width: NfcSizeTokens.scanOverlayIcon * 1.5,
                height: NfcSizeTokens.scanOverlayIcon * 1.5,
                colorFilter: ColorFilter.mode(
                  frameColor.withValues(alpha: isListening ? 1 : 0.5),
                  BlendMode.srcIn,
                ),
              )
              .animate(
                onPlay: isListening ? (c) => c.repeat(reverse: true) : null,
                autoPlay: isListening,
              )
              .scale(
                begin: const Offset(0.92, 0.92),
                end: const Offset(1.08, 1.08),
                duration: NfcMotionTokens.pulse,
              )
              .fadeIn(duration: NfcMotionTokens.normal),
          ?child,
        ],
      ),
    );
  }

  List<Widget> _corners(Color color) {
    const inset = NfcSpacingTokens.lg;
    const size = NfcSizeTokens.cornerBracket;
    Widget corner(String asset, Alignment alignment) {
      return Positioned.fill(
        child: Align(
          alignment: alignment,
          child: Padding(
            padding: const EdgeInsets.all(inset),
            child: SvgPicture.asset(
              asset,
              width: size,
              height: size,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
          ),
        ),
      );
    }

    return [
      corner(NfcAssets.cornerTl, Alignment.topLeft),
      corner(NfcAssets.cornerTr, Alignment.topRight),
      corner(NfcAssets.cornerBl, Alignment.bottomLeft),
      corner(NfcAssets.cornerBr, Alignment.bottomRight),
    ];
  }
}
