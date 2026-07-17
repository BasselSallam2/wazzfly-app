import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_shape.dart';
import '../app_spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.borderColor,
    this.background,
    this.borderRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? background;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppShape.brMd;
    final inner = Padding(padding: padding, child: child);

    final container = Container(
      decoration: BoxDecoration(
        color: background ?? AppColors.surfaceContainerLowest,
        borderRadius: radius,
        border: Border.all(
          color: (borderColor ?? AppColors.outlineVariant).withValues(alpha: 0.6),
        ),
      ),
      child: onTap == null ? inner : null,
    );

    if (onTap == null) return container;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: container.copyWith(child: inner),
      ),
    );
  }
}

extension on Container {
  Container copyWith({Widget? child}) => Container(
        key: key,
        alignment: alignment,
        padding: padding,
        decoration: decoration,
        foregroundDecoration: foregroundDecoration,
        constraints: constraints,
        margin: margin,
        transform: transform,
        transformAlignment: transformAlignment,
        clipBehavior: clipBehavior,
        child: child ?? this.child,
      );
}
