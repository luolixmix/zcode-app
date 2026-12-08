import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Apple-style rounded modal sheet with clean grabber handle.
Future<T?> showZrSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  double? maxHeightFactor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    useSafeArea: false,
    isScrollControlled: isScrollControlled,
    builder: (sheetContext) {
      final zt = sheetContext.zt;
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;
      final mediaQuery = MediaQuery.of(sheetContext);
      final safeBottom = math.max(
        mediaQuery.padding.bottom,
        mediaQuery.viewPadding.bottom,
      );
      final keyboardInset = mediaQuery.viewInsets.bottom;
      final bottomPadding = keyboardInset > 0
          ? 8.0
          : (safeBottom > 0 ? safeBottom + 10.0 : 16.0);

      return AnimatedPadding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOutCubic,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          child: Container(
            color: isDark ? zt.surface : zt.bg,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: maxHeightFactor == null
                    ? mediaQuery.size.height * 0.9
                    : mediaQuery.size.height * maxHeightFactor,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    key: const Key('zr-sheet-handle'),
                    width: 36,
                    height: 5,
                    margin: const EdgeInsets.only(top: 9, bottom: 4),
                    decoration: BoxDecoration(
                      color: zt.textTertiary.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  Flexible(child: Builder(builder: builder)),
                  SizedBox(height: bottomPadding),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
