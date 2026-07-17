import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/theme/components/app_card.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../data/dtos/project_dto.dart';
import '../../../../upload/presentation/upload_provider.dart';
import '../../controllers/projects_providers.dart';

class MilestoneDeliverScreen extends ConsumerStatefulWidget {
  const MilestoneDeliverScreen({
    super.key,
    required this.projectId,
    required this.milestoneId,
  });
  final String projectId;
  final String milestoneId;

  @override
  ConsumerState<MilestoneDeliverScreen> createState() =>
      _MilestoneDeliverScreenState();
}

class _MilestoneDeliverScreenState
    extends ConsumerState<MilestoneDeliverScreen> {
  PlatformFile? _file;
  bool _busy = false;
  double _progress = 0;
  String? _error;

  Future<void> _pick() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
    if (res != null && res.files.isNotEmpty) {
      setState(() {
        _file = res.files.single;
        _error = null;
      });
    }
  }

  Future<void> _submit() async {
    if (_file == null || _file!.path == null) return;
    setState(() {
      _busy = true;
      _error = null;
      _progress = 0;
    });
    try {
      final upload = await ref.read(uploadRemoteDsProvider).uploadFile(
            filePath: _file!.path!,
            folder: 'deliveries',
          );
      setState(() => _progress = 0.6);
      await ref.read(projectActionProvider.notifier).deliverMilestone(
            projectId: widget.projectId,
            milestoneId: widget.milestoneId,
            fileKey: upload.key,
          );
      setState(() => _progress = 1);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Milestone delivered')),
      );
      context.pop();
    } catch (e) {
      setState(() => _error = e is Failure ? e.message : e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectByIdProvider(widget.projectId));

    return projectAsync.when(
      loading: () => const AppScaffold(
        appBar: AppAppBar(title: 'Deliver milestone'),
        body: AppLoader(),
      ),
      error: (e, _) => AppScaffold(
        appBar: const AppAppBar(title: 'Deliver milestone'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              e is Failure ? e.message : e.toString(),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
      data: (ProjectDto project) {
        if (project.status != 'in-progress') {
          return AppScaffold(
            appBar: const AppAppBar(title: 'Deliver milestone'),
            body: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Milestone delivery is only available while the project is in progress. '
                    'This project is "${project.status}".',
                    style: AppTypography.bodyMd,
                    textAlign: TextAlign.center,
                  ),
                  const Gap(AppSpacing.lg),
                  AppButton.primary(
                    label: 'Go back',
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),
          );
        }
        return _deliverForm(context);
      },
    );
  }

  Widget _deliverForm(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Deliver milestone'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Upload the deliverable as a single ZIP. The client will be notified to review.',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const Gap(AppSpacing.lg),
            AppCard(
              child: Column(
                children: [
                  const Icon(
                    Icons.folder_zip_outlined,
                    size: 56,
                    color: AppColors.primary,
                  ),
                  const Gap(AppSpacing.sm),
                  Text(
                    _file?.name ?? 'No file selected',
                    style: AppTypography.bodyMd
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const Gap(AppSpacing.xs),
                  if (_file != null)
                    Text(
                      _readable(_file!.size),
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  const Gap(AppSpacing.md),
                  AppButton.secondary(
                    label: _file == null ? 'Choose ZIP' : 'Replace file',
                    icon: const Icon(Icons.upload_file_outlined, size: 18),
                    onPressed: _busy ? null : _pick,
                  ),
                ],
              ),
            ),
            if (_busy) ...[
              const Gap(AppSpacing.md),
              LinearProgressIndicator(value: _progress),
            ],
            if (_error != null) ...[
              const Gap(AppSpacing.md),
              Text(
                _error!,
                style: AppTypography.bodySm.copyWith(color: AppColors.error),
              ),
            ],
            const Gap(AppSpacing.xl),
            AppButton.primary(
              label: 'Submit delivery',
              loading: _busy,
              onPressed: _file == null || _busy ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }

  String _readable(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1024 / 1024).toStringAsFixed(2)} MB';
  }
}
