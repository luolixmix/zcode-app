import 'package:flutter/material.dart';

import '../theme.dart';

/// Clean Apple capsule badge using system sans-serif with tabular numerals.
class HwChip extends StatelessWidget {
  const HwChip({super.key, required this.text, this.color, this.icon});

  final String text;
  final Color? color;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    final effectiveColor = color ?? zt.textLo;

    final label = Text(
      text,
      style: zrTabular(
        fontSize: 11,
        weight: FontWeight.w600,
        letterSpacing: -0.1,
        color: effectiveColor,
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: effectiveColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            IconTheme.merge(
              data: IconThemeData(color: effectiveColor, size: 12),
              child: icon!,
            ),
            const SizedBox(width: 4),
          ],
          label,
        ],
      ),
    );
  }
}
