import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

enum TactileVariant { normal, primary, danger }

/// Apple-style flat pill/rounded button with clean opacity press feedback.
class TactileButton extends StatefulWidget {
  const TactileButton({
    super.key,
    this.label,
    this.child,
    this.onPressed,
    this.variant = TactileVariant.normal,
    this.icon,
    this.height = 42,
  });

  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;
  final TactileVariant variant;
  final Widget? icon;
  final double height;

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final zt = context.zt;
    final enabled = widget.onPressed != null;

    final Color background;
    final Color foreground;
    switch (widget.variant) {
      case TactileVariant.normal:
        background = zt.field;
        foreground = zt.textHi;
      case TactileVariant.primary:
        background = zt.accent;
        foreground = zt.onAccent;
      case TactileVariant.danger:
        background = zt.danger;
        foreground = Colors.white;
    }

    final Widget contentChild = widget.child ??
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.icon != null) ...[
              IconTheme.merge(
                data: IconThemeData(color: foreground, size: 17),
                child: widget.icon!,
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                widget.label ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: foreground,
                ),
              ),
            ),
          ],
        );

    final button = AnimatedOpacity(
      duration: const Duration(milliseconds: 100),
      opacity: !enabled ? 0.42 : (_pressed ? 0.68 : 1.0),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        scale: enabled && _pressed ? 0.98 : 1.0,
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: contentChild,
            ),
          ),
        ),
      ),
    );

    if (!enabled) return button;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onTapDown: (_) {
          _setPressed(true);
          HapticFeedback.selectionClick();
        },
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: button,
      ),
    );
  }
}
