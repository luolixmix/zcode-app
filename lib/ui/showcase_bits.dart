import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

class ZrSectionHead extends StatelessWidget {
  const ZrSectionHead({
    super.key,
    required this.title,
    this.badge,
    this.badgeColor,
    this.trailing,
  });

  final String title;
  final String? badge;
  final Color? badgeColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.1,
                color: zt.textLo,
              ),
            ),
          ),
          if (badge != null)
            Text(
              badge!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: badgeColor ?? zt.live,
              ),
            ),
          ?trailing,
        ],
      ),
    );
  }
}

class ZrStatusChip extends StatelessWidget {
  const ZrStatusChip({
    super.key,
    required this.label,
    required this.color,
    this.withLed = false,
  });

  final String label;
  final Color color;
  final bool withLed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (withLed) ...[
            Container(
              width: 6.5,
              height: 6.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              height: 1.1,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class ZrTelemetryItem {
  const ZrTelemetryItem({
    required this.label,
    required this.value,
    this.unit,
    this.unitColor,
    this.ledColor,
  });

  final String label;
  final String value;
  final String? unit;
  final Color? unitColor;
  final Color? ledColor;
}

class ZrTelemetryBanner extends StatelessWidget {
  const ZrTelemetryBanner({super.key, required this.items});

  final List<ZrTelemetryItem> items;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: zt.surface,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: zt.hairline, width: 0.5) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Container(
                width: 0.5,
                height: 28,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: zt.hairline,
              ),
            Expanded(child: _item(context, items[i])),
          ],
        ],
      ),
    );
  }

  Widget _item(BuildContext context, ZrTelemetryItem item) {
    final zt = context.zt;
    return Column(
      children: [
        Text(
          item.label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: zt.textLo,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            if (item.ledColor != null) ...[
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item.ledColor,
                  ),
                ),
              ),
            ],
            Text(
              item.value,
              style: zrTabular(
                fontSize: 20,
                weight: FontWeight.w700,
                letterSpacing: -0.4,
                color: zt.textHi,
              ),
            ),
            if (item.unit != null) ...[
              const SizedBox(width: 4),
              Text(
                item.unit!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: item.unitColor ?? zt.textLo,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class ZrScopeDock extends StatelessWidget {
  const ZrScopeDock({
    super.key,
    required this.label,
    required this.name,
    this.tag,
    required this.dotColor,
  });

  final String label;
  final String name;
  final String? tag;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? zt.surface : zt.surface,
        border: Border(
          top: BorderSide(color: zt.hairline, width: 0.5),
          bottom: BorderSide(color: zt.hairline, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: zt.textLo,
                  ),
                ),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: zt.textHi,
                  ),
                ),
              ],
            ),
          ),
          if (tag != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: dotColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                tag!,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: dotColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Apple-style sliding segmented control.
class ZrSegmented extends StatelessWidget {
  const ZrSegmented({
    super.key,
    required this.segments,
    required this.active,
    required this.onChanged,
  });

  final List<(String value, String label)> segments;
  final String active;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeThumb = isDark ? const Color(0xFF636366) : Colors.white;
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: isDark ? zt.surfaceHi : const Color(0xFFE3E3E8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (final (value, label) in segments)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: value == active ? null : () => onChanged(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: value == active ? activeThumb : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: value == active
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.25 : 0.10,
                              ),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          value == active ? FontWeight.w600 : FontWeight.w500,
                      letterSpacing: -0.1,
                      color: value == active ? zt.textHi : zt.textLo,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Clean Apple-style bottom docked primary button.
class ZrDockButton extends StatelessWidget {
  const ZrDockButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    final enabled = onPressed != null;
    return Container(
      decoration: BoxDecoration(
        color: zt.surface,
        border: Border(top: BorderSide(color: zt.hairline, width: 0.5)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Opacity(
            opacity: enabled ? 1.0 : 0.45,
            child: Material(
              color: zt.accent,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                splashFactory: NoSplash.splashFactory,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 18, color: zt.onAccent),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                            color: zt.onAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ZrActionLink extends StatelessWidget {
  const ZrActionLink({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.enabled = true,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final Color? color;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    final effective = enabled ? (color ?? zt.accent) : zt.textTertiary;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      splashFactory: NoSplash.splashFactory,
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: effective),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.1,
                color: effective,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ZrField extends StatelessWidget {
  const ZrField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: zt.textLo,
            ),
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

InputDecoration zrInputDecoration(BuildContext context, {String? hint}) {
  final zt = context.zt;
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: zt.textTertiary),
    filled: true,
    fillColor: zt.field,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: zt.accent, width: 1.5),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  );
}

class ZrInterpreterBar extends StatelessWidget {
  const ZrInterpreterBar({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: zt.live.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(CupertinoIcons.checkmark_circle_fill, size: 15, color: zt.live),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: zt.live,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ZrDashedBorderPainter extends CustomPainter {
  ZrDashedBorderPainter({
    required this.color,
    this.radius = 16,
    this.dash = 5,
    this.gap = 4,
    this.strokeWidth = 1.2,
  });

  final Color color;
  final double radius;
  final double dash;
  final double gap;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color;
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final next = (dist + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant ZrDashedBorderPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.dash != dash ||
      old.gap != gap ||
      old.strokeWidth != strokeWidth;
}

class ZrDashedLinePainter extends CustomPainter {
  ZrDashedLinePainter({required this.color, this.dash = 4, this.gap = 3});

  final Color color;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = color;
    final y = size.height / 2;
    var x = 0.0;
    while (x < size.width) {
      final next = (x + dash).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, y), Offset(next, y), paint);
      x = next + gap;
    }
  }

  @override
  bool shouldRepaint(covariant ZrDashedLinePainter old) => old.color != color;
}
