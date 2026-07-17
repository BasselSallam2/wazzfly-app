import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_button.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_dialog.dart';
import '../../../../core/theme/components/app_money_text.dart';
import '../../../../core/theme/components/app_text_field.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/dtos/project_create_request.dart';
import '../controllers/projects_providers.dart';

/// KWD fields use 3 decimal places; avoid float drift on sum === budget checks.
const _kwdEpsilon = 0.0005;

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class CreateProjectScreen extends ConsumerStatefulWidget {
  const CreateProjectScreen({super.key});

  @override
  ConsumerState<CreateProjectScreen> createState() =>
      _CreateProjectScreenState();
}

class _CreateProjectScreenState extends ConsumerState<CreateProjectScreen> {
  int _step = 0;
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();
  final _description = TextEditingController();
  String _projectType = 'fixed';
  final _budget = TextEditingController();
  final _deposit = TextEditingController();
  DateTime? _deadline;

  final List<_MilestoneDraft> _milestones = [
    _MilestoneDraft(),
  ];

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _budget.dispose();
    _deposit.dispose();
    for (final m in _milestones) {
      m.dispose();
    }
    super.dispose();
  }

  num get _totalMilestones =>
      _milestones.fold<num>(0, (s, m) => s + (num.tryParse(m.amount.text) ?? 0));

  Future<void> _submit() async {
    final me = ref.read(authControllerProvider).valueOrNull?.user;
    if (me == null) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait — loading your account')),
      );
      return;
    }
    final balance = me.balance ?? 0;
    if (balance < _totalMilestones) {
      final shortfall = _totalMilestones - balance;
      final goCharge = await AppDialog.confirm(
        context,
        title: 'Insufficient wallet',
        message:
            'You need at least ${_totalMilestones.toStringAsFixed(3)} KWD to fund all milestones. Charge your wallet now?',
        confirmLabel: 'Charge wallet',
      );
      if (goCharge && mounted) {
        unawaited(
          context.push(
            '/client/wallet/charge',
            extra: shortfall > 0 ? shortfall : null,
          ),
        );
      }
      return;
    }

    final err = _validateContractForSubmit();
    if (err != null) {
      _toast(err);
      return;
    }

    final req = ProjectCreateRequest(
      title: _title.text.trim(),
      description: _description.text.trim(),
      budget: num.parse(_budget.text),
      deposite: num.parse(_deposit.text),
      deadline: DateFormat('yyyy-MM-dd').format(_deadline!),
      projectType: _projectType,
      milestones: [
        for (final m in _milestones)
          MilestoneCreateInput(
            title: m.title.text.trim(),
            description: m.description.text.trim(),
            amount: num.parse(m.amount.text),
            deadline: DateFormat('yyyy-MM-dd').format(m.deadline!),
          ),
      ],
    );

    try {
      final created =
          await ref.read(projectActionProvider.notifier).create(req);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Project created')),
      );
      context.go('/client/projects/${created.id}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e is Failure ? e.message : e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(projectActionProvider).isLoading;
    return AppScaffold(
      appBar: const AppAppBar(title: 'New project'),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: Stepper(
                currentStep: _step,
                type: StepperType.vertical,
                physics: const ClampingScrollPhysics(),
                onStepContinue: () => _next(loading),
                onStepCancel:
                    _step == 0 ? null : () => setState(() => _step--),
                controlsBuilder: (ctx, details) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton.primary(
                          label: _step == 3 ? 'Submit' : 'Continue',
                          loading: loading,
                          onPressed: details.onStepContinue,
                        ),
                      ),
                      if (details.onStepCancel != null) ...[
                        const Gap(AppSpacing.sm),
                        Expanded(
                          child: AppButton.secondary(
                            label: 'Back',
                            onPressed: details.onStepCancel,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                steps: [
                  Step(
                    title: const Text('Basics'),
                    isActive: _step >= 0,
                    state: _step > 0 ? StepState.complete : StepState.indexed,
                    content: _basics(),
                  ),
                  Step(
                    title: const Text('Type & Budget'),
                    isActive: _step >= 1,
                    state: _step > 1 ? StepState.complete : StepState.indexed,
                    content: _budgetStep(),
                  ),
                  Step(
                    title: const Text('Milestones'),
                    isActive: _step >= 2,
                    state: _step > 2 ? StepState.complete : StepState.indexed,
                    content: _milestonesStep(),
                  ),
                  Step(
                    title: const Text('Review'),
                    isActive: _step >= 3,
                    content: _review(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _next(bool loading) {
    if (loading) return;
    if (_step == 0) {
      if (_title.text.trim().isEmpty || _description.text.trim().isEmpty) {
        _toast('Title and description are required');
        return;
      }
    } else if (_step == 1) {
      final b = num.tryParse(_budget.text);
      final d = num.tryParse(_deposit.text);
      if (b == null || b <= 0) return _toast('Enter a valid budget');
      if (d == null || d < 0 || d > b) {
        return _toast('Deposit must be between 0 and budget');
      }
      if (_deadline == null) return _toast('Pick a deadline');
      final today = _dateOnly(DateTime.now());
      final pd = _dateOnly(_deadline!);
      if (!pd.isAfter(today)) {
        return _toast(
          'Project deadline must be after today so milestones can end before it.',
        );
      }
    } else if (_step == 2) {
      final msg = _validateMilestonesStep();
      if (msg != null) return _toast(msg);
    } else if (_step == 3) {
      _submit();
      return;
    }
    setState(() => _step++);
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  /// Sum of milestone amounts + deposit must equal budget; each milestone before project end.
  String? _validateMilestonesStep() {
    if (_milestones.isEmpty) return 'Add at least one milestone';
    if (_deadline == null) return 'Pick a project deadline first';
    final budget = num.tryParse(_budget.text);
    final deposit = num.tryParse(_deposit.text);
    if (budget == null || budget <= 0) return 'Enter a valid budget';
    if (deposit == null || deposit < 0 || deposit > budget) {
      return 'Deposit must be between 0 and budget';
    }
    final projectEnd = _dateOnly(_deadline!);
    for (var i = 0; i < _milestones.length; i++) {
      final m = _milestones[i];
      if (m.title.text.trim().isEmpty) {
        return 'Milestone ${i + 1}: title required';
      }
      if (m.description.text.trim().isEmpty) {
        return 'Milestone ${i + 1}: description required';
      }
      final a = num.tryParse(m.amount.text);
      if (a == null || a <= 0) {
        return 'Milestone ${i + 1}: enter a valid amount';
      }
      if (m.deadline == null) {
        return 'Milestone ${i + 1}: pick a deadline';
      }
      final md = _dateOnly(m.deadline!);
      if (!md.isBefore(projectEnd)) {
        return 'Milestone ${i + 1}: deadline must be before the project deadline';
      }
    }
    final total = _totalMilestones;
    if ((total + deposit - budget).abs() > _kwdEpsilon) {
      if (total + deposit < budget) {
        return 'Milestones (${total.toStringAsFixed(3)}) + deposit (${deposit.toStringAsFixed(3)}) must equal budget (${budget.toStringAsFixed(3)}). Increase milestone amounts, add a milestone, or raise the deposit (not above budget).';
      }
      return 'Milestones (${total.toStringAsFixed(3)}) + deposit (${deposit.toStringAsFixed(3)}) exceeds budget (${budget.toStringAsFixed(3)}). Reduce amounts, remove a milestone, or lower the deposit.';
    }
    return null;
  }

  String? _validateContractForSubmit() {
    return _validateMilestonesStep();
  }

  Widget _basics() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Project title',
            controller: _title,
            textInputAction: TextInputAction.next,
          ),
          const Gap(AppSpacing.md),
          AppTextField(
            label: 'Description',
            controller: _description,
            maxLines: 6,
            minLines: 3,
          ),
        ],
      );

  Widget _budgetStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Project type', style: AppTypography.labelMd),
          const Gap(AppSpacing.sm),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'fixed', label: Text('Fixed')),
              ButtonSegment(value: 'hourly', label: Text('Hourly')),
            ],
            selected: {_projectType},
            onSelectionChanged: (s) => setState(() => _projectType = s.first),
          ),
          const Gap(AppSpacing.md),
          AppTextField(
            label: 'Budget (KWD)',
            controller: _budget,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}')),
            ],
          ),
          const Gap(AppSpacing.md),
          AppTextField(
            label: 'Deposit (KWD)',
            controller: _deposit,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}')),
            ],
            helperText: 'Held in escrow when freelancer accepts.',
          ),
          const Gap(AppSpacing.md),
          _DateField(
            label: 'Project deadline',
            value: _deadline,
            onPicked: (d) => setState(() => _deadline = d),
          ),
        ],
      );

  Widget _milestonesStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < _milestones.length; i++) ...[
            _MilestoneEditor(
              draft: _milestones[i],
              index: i,
              projectDeadline: _deadline,
              onRemove: _milestones.length > 1
                  ? () => setState(() => _milestones.removeAt(i))
                  : null,
              onChanged: () => setState(() {}),
            ),
            const Gap(AppSpacing.md),
          ],
          AppButton.secondary(
            label: 'Add milestone',
            icon: const Icon(Icons.add, size: 18),
            onPressed: () =>
                setState(() => _milestones.add(_MilestoneDraft())),
          ),
          const Gap(AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total of milestones', style: AppTypography.labelMd),
              AppMoneyText(
                _totalMilestones,
                style: AppTypography.bodyMd.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      );

  Widget _review() {
    final me = ref.watch(authControllerProvider).valueOrNull?.user;
    if (me == null) {
      return AppCard(
        child: Text(
          'Loading wallet…',
          style: AppTypography.bodySm.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      );
    }
    final balance = me.balance ?? 0;
    final ok = balance >= _totalMilestones;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_title.text, style: AppTypography.h3),
          const Gap(AppSpacing.xs),
          Text(
            _description.text,
            style: AppTypography.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const Divider(height: AppSpacing.lg),
          _row('Type', _projectType),
          _row('Budget', '${_budget.text} KWD'),
          _row('Deposit', '${_deposit.text} KWD'),
          _row(
            'Deadline',
            _deadline == null ? '—' : DateFormat.yMMMd().format(_deadline!),
          ),
          _row('Milestones', '${_milestones.length}'),
          _row('Total milestones', _totalMilestones.toStringAsFixed(3)),
          _row(
            'Milestones + deposit',
            '${(_totalMilestones + (num.tryParse(_deposit.text) ?? 0)).toStringAsFixed(3)} KWD',
          ),
          _row('Budget (must match)', '${_budget.text} KWD'),
          const Divider(height: AppSpacing.lg),
          Row(
            children: [
              Icon(
                ok ? Icons.check_circle : Icons.warning_amber,
                color: ok ? AppColors.success : AppColors.warning,
              ),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Text(
                  ok
                      ? 'Wallet has enough to fund all milestones.'
                      : 'Wallet balance ${balance.toStringAsFixed(3)} KWD is below total milestones.',
                  style: AppTypography.bodySm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l,
              style: AppTypography.bodySm
                  .copyWith(color: AppColors.onSurfaceVariant),
            ),
            Text(v, style: AppTypography.bodySm),
          ],
        ),
      );
}

class _MilestoneDraft {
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

class _MilestoneEditor extends StatelessWidget {
  const _MilestoneEditor({
    required this.draft,
    required this.index,
    required this.projectDeadline,
    required this.onChanged,
    this.onRemove,
  });

  final _MilestoneDraft draft;
  final int index;
  final DateTime? projectDeadline;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = _dateOnly(now);
    DateTime firstDate = today;
    DateTime lastDate = DateTime(now.year + 5, 12, 31);
    if (projectDeadline != null) {
      final p = _dateOnly(projectDeadline!);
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
          _DateField(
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

class _DateField extends StatelessWidget {
  const _DateField({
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
    final fd = firstDate ?? _dateOnly(now);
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
