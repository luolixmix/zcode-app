import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Apple inset-grouped rounded card replacing the legacy beveled card.
class BevelCard extends StatefulWidget {
  const BevelCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 10),
    this.radius = 16.0,
    this.onTap,
    this.accent = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;
  final VoidCallback? onTap;
  final bool accent;

  @override
  State<BevelCard> createState() => _BevelCardState();
}

class _BevelCardState extends State<BevelCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final interactive = widget.onTap != null;

    final fill = widget.accent
        ? Color.alphaBlend(zt.accentSubtle, zt.surface)
        : zt.surface;
    final border = widget.accent
        ? Border.all(color: zt.accentBorder, width: 1.0)
        : (isDark ? Border.all(color: zt.hairline, width: 0.5) : null);
    final shadows = isDark
        ? const <BoxShadow>[]
        : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ];

    Widget content = AnimatedOpacity(
      duration: const Duration(milliseconds: 110),
      opacity: interactive && _pressed ? 0.78 : 1.0,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        scale: interactive && _pressed ? 0.988 : 1.0,
        child: Container(
          margin: widget.margin,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(widget.radius),
            border: border,
            boxShadow: shadows,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(widget.radius),
              splashFactory: NoSplash.splashFactory,
              highlightColor: zt.textHi.withValues(alpha: 0.03),
              child: Padding(padding: widget.padding, child: widget.child),
            ),
          ),
        ),
      ),
    );

    if (interactive) {
      content = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Listener(
          onPointerDown: (_) {
            _setPressed(true);
            HapticFeedback.selectionClick();
          },
          onPointerUp: (_) => _setPressed(false),
          onPointerCancel: (_) => _setPressed(false),
          child: content,
        ),
      );
    }

    return content;
  }
}
