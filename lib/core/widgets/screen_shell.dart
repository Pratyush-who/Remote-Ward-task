import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Standard screen body: safe area, keyboard-aware scrolling, centred
/// max-width column, consistent horizontal padding.
class ScreenShell extends StatelessWidget {
  const ScreenShell({
    super.key,
    required this.child,
    this.bottom,
    this.appBar,
    this.padding = const EdgeInsets.fromLTRB(24, 16, 24, 24),
  });

  final Widget child;

  /// Pinned action area (e.g. Continue button) that stays above the keyboard.
  final Widget? bottom;
  final PreferredSizeWidget? appBar;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: padding,
                      child: child,
                    ),
                  ),
                  if (bottom != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                      child: bottom,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
