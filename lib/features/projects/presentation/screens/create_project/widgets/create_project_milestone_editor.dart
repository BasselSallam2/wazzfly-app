import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/theme/components/app_text_field.dart';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class MilestoneDraft {
  final TextEditingController title = TextEditingController();
  final TextEditingController description = TextEditingController();
  final TextEditingController amount = TextEditingController();
  DateTime? deadline;

  void dispose() {
    title.dispose();
    description.dispose();
    amount.dispose();
  }
}

class MilestoneEditor extends StatelessWidget {
  const MilestoneEditor({
    super.key,
    required this.draft,
    required this.index,
    required this.projectDeadline,
    required this.onChanged,
    this.onRemove,
  });

  final MilestoneDraft draft;
  final int index;
  final DateTime? projectDeadline;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = dateOnly(now);
    DateTime firstDate = today;
    DateTime lastDate = DateTime(now.year + 5, 12, 31);
    if (projectDeadline != null) {
      final p = dateOnly(projectDeadline!);
      final lastMilestone = p.subtract(const Duration(days: 1));
      lastDate = lastMilestone;
      if (lastMilestone.isBefore(today)) {
        firstDate = lastMilestone;
      }
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Milestone ${index + 1}',
                  style: AppTypography.bodyMd
                      .copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (onRemove != null)
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                  onPressed: onRemove,
                ),
            ],
          ),
          const Gap(AppSpacing.sm),
          AppTextField(
            label: 'Milestone title',
            controller: draft.title,
            onChanged: (_) => onChanged(),
          ),
          const Gap(AppSpacing.sm),
          AppTextField(
            label: 'Description',
            controller: draft.description,
            maxLines: 4,
            minLines: 2,
            onChanged: (_) => onChanged(),
          ),
          const Gap(AppSpacing.sm),
          AppTextField(
            label: 'Amount (KWD)',
            controller: draft.amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}')),
            ],
            onChanged: (_) => onChanged(),
          ),
          const Gap(AppSpacing.sm),
          DateField(
            label: 'Deadline (before project end)',
            value: draft.deadline,
            firstDate: firstDate,
            lastDate: lastDate,
            onPicked: (d) {
              draft.deadline = d;
              onChanged();
            },
          ),
        ],
      ),
    );
  }
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onPicked,
    this.firstDate,
    this.lastDate,
  });
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onPicked;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final fd = firstDate ?? dateOnly(now);
    var ld = lastDate ?? DateTime(now.year + 5, 12, 31);
    if (ld.isBefore(fd)) {
      ld = fd;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelMd),
        const Gap(AppSpacing.sm),
        InkWell(
          onTap: () async {
            var initial = value ?? fd;
            if (initial.isBefore(fd)) initial = fd;
            if (initial.isAfter(ld)) initial = ld;
            final picked = await showDatePicker(
              context: context,
              initialDate: initial,
              firstDate: fd,
              lastDate: ld,
            );
            if (picked != null) onPicked(picked);
          },
          child: InputDecorator(
            decoration: const InputDecoration(),
            child: Row(
              children: [
                const Icon(
                  Icons.event_outlined,
                  color: AppColors.onSurfaceVariant,
                ),
                const Gap(AppSpacing.sm),
                Text(
                  value == null
                      ? 'Pick a date'
                      : DateFormat.yMMMMd().format(value!),
                  style: AppTypography.bodyMd,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
