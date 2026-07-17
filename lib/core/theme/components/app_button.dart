import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_shape.dart';
import '../app_spacing.dart';
import '../app_typography.dart';

enum AppButtonVariant { primary, secondary, tertiary, danger }

enum AppButtonSize { md, lg }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.lg,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  factory AppButton.primary({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    bool loading = false,
    Widget? icon,
    AppButtonSize size = AppButtonSize.lg,
    bool expand = true,
  }) =>
      AppButton(
        key: key,
        label: label,
        onPressed: onPressed,
        loading: loading,
        icon: icon,
        size: size,
        expand: expand,
      );

  factory AppButton.secondary({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    bool loading = false,
    Widget? icon,
    AppButtonSize size = AppButtonSize.lg,
    bool expand = true,
  }) =>
      AppButton(
        key: key,
        label: label,
        onPressed: onPressed,
        loading: loading,
        icon: icon,
        size: size,
        expand: expand,
        variant: AppButtonVariant.secondary,
      );

  factory AppButton.tertiary({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    Widget? icon,
    AppButtonSize size = AppButtonSize.md,
    bool expand = false,
  }) =>
      AppButton(
        key: key,
        label: label,
        onPressed: onPressed,
        icon: icon,
        size: size,
        expand: expand,
        variant: AppButtonVariant.tertiary,
      );

  factory AppButton.danger({
    Key? key,
    required String label,
    VoidCallback? onPressed,
    bool loading = false,
    Widget? icon,
    AppButtonSize size = AppButtonSize.lg,
    bool expand = true,
  }) =>
      AppButton(
        key: key,
        label: label,
        onPressed: onPressed,
        loading: loading,
        icon: icon,
        size: size,
        expand: expand,
        variant: AppButtonVariant.danger,
      );

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final Widget? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final h = size == AppButtonSize.lg ? 48.0 : 40.0;
    final disabled = onPressed == null || loading;

    final child = loading
        ? const SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                icon!,
                const Gap(AppSpacing.sm),
              ],
              Text(label),
            ],
          );

    final btn = switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
          onPressed: disabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            minimumSize: Size.fromHeight(h),
            shape: AppShape.roundedSm,
            textStyle: AppTypography.labelMd,
            elevation: 0,
          ),
          child: child,
        ),
      AppButtonVariant.secondary => OutlinedButton(
          onPressed: disabled ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.onSurface,
            minimumSize: Size.fromHeight(h),
            shape: AppShape.roundedSm,
            textStyle: AppTypography.labelMd,
            side: const BorderSide(color: AppColors.outline),
          ),
          child: child,
        ),
      AppButtonVariant.tertiary => TextButton(
          onPressed: disabled ? null : onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.tertiary,
            textStyle: AppTypography.labelMd,
            minimumSize: Size.fromHeight(h),
          ),
          child: child,
        ),
      AppButtonVariant.danger => ElevatedButton(
          onPressed: disabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: AppColors.onError,
            minimumSize: Size.fromHeight(h),
            shape: AppShape.roundedSm,
            textStyle: AppTypography.labelMd,
            elevation: 0,
          ),
          child: child,
        ),
    };

    if (!expand) {
      return IntrinsicWidth(child: btn);
    }
    return SizedBox(width: double.infinity, child: btn);
  }
}
