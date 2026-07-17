import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_shape.dart';
import '../app_typography.dart';

/// Renders a colored pill for project / milestone / ticket statuses.
/// Status spelling matches backend exactly (including `delevired`).
class AppStatusChip extends StatelessWidget {
  const AppStatusChip(
    this.status, {
    super.key,
    this.dense = false,
    this.isProject = false,
  });

  final String status;
  final bool dense;

  /// When true, [status] is interpreted as a **project** status so `pending`
  /// can show "Awaiting approval" instead of the milestone/ticket "Pending" label.
  final bool isProject;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, String label) = _resolve(status, isProject: isProject);
    final padH = dense ? 8.0 : 10.0;
    final padV = dense ? 3.0 : 4.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppShape.brFull,
      ),
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(color: fg),
      ),
    );
  }

  static (Color, Color, String) _resolve(String s, {required bool isProject}) {
    final sl = s.toLowerCase();
    if (isProject && sl == 'pending') {
      return (
        AppColors.warningContainer,
        AppColors.warning,
        'Awaiting approval',
      );
    }
    switch (sl) {
      // project
      case 'open':
        return (AppColors.infoContainer, AppColors.info, 'Open');
      case 'in-progress':
      case 'in_progress':
        return (AppColors.infoContainer, AppColors.info, 'In Progress');
      case 'completed':
        return (AppColors.successContainer, AppColors.success, 'Completed');
      case 'cancelled':
        return (AppColors.surfaceContainerHigh, AppColors.slateGrey, 'Cancelled');
      case 'rejected':
        return (AppColors.errorContainer, AppColors.error, 'Rejected');
      // milestone
      case 'pending':
        return (AppColors.warningContainer, AppColors.warning, 'Pending');
      case 'delevired':
      case 'delivered':
        return (AppColors.warningContainer, AppColors.warning, 'Delivered');
      case 'approved':
        return (AppColors.successContainer, AppColors.success, 'Approved');
      // ticket
      case 'closed':
        return (AppColors.surfaceContainerHigh, AppColors.slateGrey, 'Closed');
      // transaction
      case 'charge':
        return (AppColors.successContainer, AppColors.success, 'Charge');
      case 'transfer':
        return (AppColors.infoContainer, AppColors.info, 'Transfer');
      case 'withdrawal':
        return (AppColors.warningContainer, AppColors.warning, 'Withdrawal');
      default:
        return (AppColors.surfaceContainerHigh, AppColors.onSurfaceVariant, s);
    }
  }
}
