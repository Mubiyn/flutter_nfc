import 'package:flutter/material.dart';

import '../tokens/nfc_spacing_tokens.dart';

class NfcScaffold extends StatelessWidget {
  const NfcScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.navigationRail,
    this.showBack = false,
  });

  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? navigationRail;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final content = Scaffold(
      appBar: title != null
          ? AppBar(
              title: Text(title!),
              leading: showBack
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.of(context).maybePop(),
                    )
                  : null,
              actions: actions,
            )
          : null,
      body: SafeArea(child: body),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );

    if (navigationRail == null) return content;

    return Row(
      children: [
        navigationRail!,
        Expanded(child: content),
      ],
    );
  }
}

class NfcPagePadding extends StatelessWidget {
  const NfcPagePadding({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(NfcSpacingTokens.md),
      child: child,
    );
  }
}
