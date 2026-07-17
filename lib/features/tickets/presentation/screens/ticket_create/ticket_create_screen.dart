import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/theme/components/app_text_field.dart';
import '../../../../../core/util/mongo_id.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../../data/dtos/ticket_dtos.dart';
import '../../controllers/tickets_providers.dart';

class TicketCreateScreen extends ConsumerStatefulWidget {
  const TicketCreateScreen({super.key, this.initialProjectId});
  final String? initialProjectId;

  @override
  ConsumerState<TicketCreateScreen> createState() => _TicketCreateScreenState();
}

class _TicketCreateScreenState extends ConsumerState<TicketCreateScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _project = TextEditingController();

  @override
  void initState() {
    super.initState();
    final id = widget.initialProjectId;
    if (id != null && id.isNotEmpty && isValidMongoObjectId(id)) {
      _project.text = id;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _project.dispose();
    super.dispose();
  }

  Future<void> _submit(String type) async {
    if (!_form.currentState!.validate()) return;
    final ctrl = ref.read(ticketCreateProvider.notifier);
    try {
      final projectRaw = _project.text.trim();
      final created = await ctrl.submit(
        CreateTicketRequest(
          type: type,
          title: _title.text.trim(),
          description: _desc.text.trim(),
          project:
              projectRaw.isEmpty ? null : projectRaw,
        ),
      );
      if (!mounted) return;
      context.pushReplacement('/tickets/${created.id}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create ticket: $e')),
      );
    }
  }

  bool get _projectFromRoute =>
      widget.initialProjectId != null &&
      widget.initialProjectId!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).valueOrNull?.user;
    final type = user?.type == 'client' ? 'refund' : 'scam';
    final saving = ref.watch(ticketCreateProvider).isLoading;

    return AppScaffold(
      appBar: const AppAppBar(title: 'New ticket'),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.infoContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.info),
                  const Gap(AppSpacing.sm),
                  Expanded(
                    child: Text(
                      type == 'refund'
                          ? 'You\'re opening a refund ticket. Our team reviews these within 24h.'
                          : 'You\'re reporting suspected scam activity. Our team will review immediately.',
                      style: AppTypography.bodySm,
                    ),
                  ),
                ],
              ),
            ),
            const Gap(AppSpacing.lg),
            AppTextField(
              label: 'Title',
              controller: _title,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const Gap(AppSpacing.md),
            AppTextField(
              label: 'Description',
              controller: _desc,
              maxLines: 6,
              minLines: 5,
              validator: (v) =>
                  (v == null || v.trim().length < 10) ? 'Tell us a bit more' : null,
            ),
            const Gap(AppSpacing.md),
            if (_projectFromRoute) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.link,
                      size: 20,
                      color: AppColors.onSurfaceVariant,
                    ),
                    const Gap(AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Linked to this project. Our team can see the project context.',
                        style: AppTypography.bodySm,
                      ),
                    ),
                  ],
                ),
              ),
            ] else
              AppTextField(
                label: 'Related project ID (optional)',
                hint: 'Paste the 24-character project ID',
                controller: _project,
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return null;
                  if (!isValidMongoObjectId(t)) {
                    return 'Enter a valid project ID or leave empty';
                  }
                  return null;
                },
              ),
            const Gap(AppSpacing.xl),
            AppButton.primary(
              label: saving ? 'Submitting…' : 'Submit ticket',
              onPressed: saving ? null : () => _submit(type),
            ),
          ],
        ),
      ),
    );
  }
}
