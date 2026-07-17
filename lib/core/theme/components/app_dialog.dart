import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_shape.dart';
import '../app_spacing.dart';
import '../app_typography.dart';
import 'app_button.dart';

class AppDialog {
  AppDialog._();

  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    String? message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: AppShape.roundedLg,
        backgroundColor: AppColors.surfaceContainerLowest,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: AppTypography.h3),
              if (message != null) ...[
                const Gap(AppSpacing.sm),
                Text(
                  message,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
              const Gap(AppSpacing.lg),
              // Stacked full-width actions avoid Row overflow with long labels (e.g. "Charge wallet").
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  destructive
                      ? AppButton.danger(
                          label: confirmLabel,
                          onPressed: () => Navigator.of(ctx).pop(true),
                        )
                      : AppButton.primary(
                          label: confirmLabel,
                          onPressed: () => Navigator.of(ctx).pop(true),
                        ),
                  const Gap(AppSpacing.sm),
                  AppButton.secondary(
                    label: cancelLabel,
                    onPressed: () => Navigator.of(ctx).pop(false),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return result ?? false;
  }
}

class AppBottomSheet {
  AppBottomSheet._();

  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.outlineVariant,
                      borderRadius: AppShape.brFull,
                    ),
                  ),
                ),
                const Gap(AppSpacing.md),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
