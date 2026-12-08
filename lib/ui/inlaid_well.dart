import 'package:flutter/material.dart';

import '../theme.dart';

/// Clean Apple inset fill surface replacing the legacy recessed hardware slot.
class InlaidWell extends StatelessWidget {
  const InlaidWell({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    this.radius = 12.0,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: context.zt.field,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
