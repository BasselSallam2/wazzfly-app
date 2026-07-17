import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/util/remote_media_url.dart';

class EditProfileCertificateList extends StatelessWidget {
  const EditProfileCertificateList({
    super.key,
    required this.certificates,
    required this.onRemove,
  });

  final List<Map<String, dynamic>> certificates;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < certificates.length; i++)
          Builder(
            builder: (context) {
              final cert = Map<String, dynamic>.from(certificates[i]);
              final title = (cert['title'] as String?)?.trim();
              final hasTitle = title != null && title.isNotEmpty;
              final imgUrl = certificateImageUrlFromMap(cert);
              return AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (imgUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          imgUrl,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.broken_image_outlined,
                            size: 40,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      )
                    else
                      const Icon(
                        Icons.workspace_premium_outlined,
                        color: AppColors.primary,
                      ),
                    const Gap(AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (hasTitle)
                            Text(
                              title,
                              style: AppTypography.bodyMd
                                  .copyWith(fontWeight: FontWeight.w600),
                            ),
                          if ((cert['issuer'] as String?)?.isNotEmpty ?? false)
                            Text(
                              hasTitle
                                  ? 'Issuer: ${cert['issuer']}'
                                  : (cert['issuer'] as String?) ?? '',
                              style: hasTitle
                                  ? null
                                  : AppTypography.bodyMd.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                            ),
                          if (cert['issuedAt'] != null)
                            Text(
                              'Issued: ${_fmtDate(cert['issuedAt'])}',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                      onPressed: () => onRemove(i),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

String _fmtDate(dynamic v) {
  if (v == null) {
    return '';
  }
  if (v is DateTime) {
    return DateFormat.yMMMd().format(v);
  }
  final p = DateTime.tryParse(v.toString());
  if (p != null) {
    return DateFormat.yMMMd().format(p);
  }
  return v.toString();
}
