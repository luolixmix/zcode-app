import 'package:flutter/material.dart';

import '../state/session_status.dart';
import '../theme.dart';

/// Understated Apple semantic status dot without hardware LED bezel.
class StatusLed extends StatelessWidget {
  const StatusLed({
    super.key,
    required this.status,
    this.size = 8.0,
    this.showGlow = true,
    this.semanticLabel,
  });

  final SessionStatus? status;
  final double size;
  final bool showGlow;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final color = context.zt.statusColor(status);
    final halo = showGlow && status == SessionStatus.live;

    final dot = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: halo
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.28),
                  blurRadius: 0,
                  spreadRadius: 2.5,
                ),
              ]
            : null,
      ),
    );

    if (semanticLabel != null) {
      return Semantics(label: semanticLabel, child: dot);
    }

    return dot;
  }
}
