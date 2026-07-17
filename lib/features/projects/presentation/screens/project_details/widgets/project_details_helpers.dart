import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../../core/error/failure.dart';
import '../../../../../../core/theme/components/app_dialog.dart';
import '../../../../../../core/theme/components/app_text_field.dart';
import '../../../../../../core/util/remote_media_url.dart';
import '../../../../data/dtos/project_dto.dart';
import '../../../controllers/projects_providers.dart';

String fmtDate(String iso) {
  if (iso.isEmpty) return '—';
  try {
    return DateFormat.yMMMd().format(DateTime.parse(iso).toLocal());
  } catch (_) {
    return iso;
  }
}

Future<String?> askReason(
  BuildContext context, {
  bool required = false,
}) async {
  final c = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Reason'),
      content: AppTextField(
        controller: c,
        hint: 'Tell them why',
        maxLines: 4,
        minLines: 2,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            final t = c.text.trim();
            if (required && t.isEmpty) return;
            Navigator.of(ctx).pop(t);
          },
          child: const Text('Submit'),
        ),
      ],
    ),
  );
}

Future<void> openMilestoneDeliveryUrl(
  BuildContext context,
  MilestoneDto milestone,
) async {
  final u = milestoneDeliveryStreamUrlFromValue(milestone.deliveryFile);
  if (u == null) return;
  final uri = Uri.tryParse(u);
  if (uri == null) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid download link')),
      );
    }
    return;
  }
  try {
    if (!await canLaunchUrl(uri)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open download link')),
        );
      }
      return;
    }
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open download link')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open download: $e')),
      );
    }
  }
}

bool canClientCancel(String status) {
  return status != 'completed' && status != 'cancelled';
}

Future<void> cancelProject(
  BuildContext context,
  WidgetRef ref,
  String projectId,
) async {
  final ok = await AppDialog.confirm(
    context,
    title: 'Cancel this project?',
    message:
        'The project will be marked as cancelled. This cannot be undone from the app.',
    confirmLabel: 'Cancel project',
  );
  if (!ok || !context.mounted) return;
  try {
    await ref.read(projectActionProvider.notifier).cancel(projectId);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Project cancelled')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is Failure ? e.message : e.toString()),
        ),
      );
    }
  }
}
