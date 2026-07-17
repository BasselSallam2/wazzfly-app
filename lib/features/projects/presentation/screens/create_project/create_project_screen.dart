import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/theme/components/app_dialog.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../../data/dtos/project_create_request.dart';
import '../../controllers/projects_providers.dart';
import 'widgets/create_project_basics_step.dart';
import 'widgets/create_project_budget_step.dart';
import 'widgets/create_project_milestone_editor.dart';
import 'widgets/create_project_milestones_step.dart';
import 'widgets/create_project_review_step.dart';

/// KWD fields use 3 decimal places; avoid float drift on sum === budget checks.
const _kwdEpsilon = 0.0005;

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

  final List<MilestoneDraft> _milestones = [
    MilestoneDraft(),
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

  num get _totalMilestones => _milestones
      .fold<num>(0, (s, m) => s + (num.tryParse(m.amount.text) ?? 0));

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
                    content: CreateProjectBasicsStep(
                      titleController: _title,
                      descriptionController: _description,
                    ),
                  ),
                  Step(
                    title: const Text('Type & Budget'),
                    isActive: _step >= 1,
                    state: _step > 1 ? StepState.complete : StepState.indexed,
                    content: CreateProjectBudgetStep(
                      projectType: _projectType,
                      onProjectTypeChanged: (v) =>
                          setState(() => _projectType = v),
                      budgetController: _budget,
                      depositController: _deposit,
                      deadline: _deadline,
                      onDeadlinePicked: (d) => setState(() => _deadline = d),
                    ),
                  ),
                  Step(
                    title: const Text('Milestones'),
                    isActive: _step >= 2,
                    state: _step > 2 ? StepState.complete : StepState.indexed,
                    content: CreateProjectMilestonesStep(
                      milestones: _milestones,
                      projectDeadline: _deadline,
                      totalMilestones: _totalMilestones,
                      onRemoveAt: (i) =>
                          setState(() => _milestones.removeAt(i)),
                      onAdd: () =>
                          setState(() => _milestones.add(MilestoneDraft())),
                      onChanged: () => setState(() {}),
                    ),
                  ),
                  Step(
                    title: const Text('Review'),
                    isActive: _step >= 3,
                    content: CreateProjectReviewStep(
                      title: _title.text,
                      description: _description.text,
                      projectType: _projectType,
                      budget: _budget.text,
                      deposit: _deposit.text,
                      deadline: _deadline,
                      milestonesCount: _milestones.length,
                      totalMilestones: _totalMilestones,
                    ),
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
      final today = dateOnly(DateTime.now());
      final pd = dateOnly(_deadline!);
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
    final projectEnd = dateOnly(_deadline!);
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
      final md = dateOnly(m.deadline!);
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
}
