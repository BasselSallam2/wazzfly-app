import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/error_display.dart';
import '../../../../core/util/remote_media_url.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_button.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_text_field.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../upload/presentation/upload_provider.dart';
import '../controllers/profile_providers.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key, this.tab});
  final String? tab;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final _name = TextEditingController();
  late final _phone = TextEditingController();
  late final _bio = TextEditingController();
  late final _orgName = TextEditingController();
  late final _orgAddress = TextEditingController();
  late final _orgMail = TextEditingController();
  final _newSkill = TextEditingController();
  final _certTitle = TextEditingController();
  final _certIssuer = TextEditingController();
  final List<String> _skills = [];
  final List<Map<String, dynamic>> _certs = [];
  String? _imageUrl;
  String? _avatarPreviewUrl;
  DateTime _certIssuedAt = DateTime.now();
  String? _certKey;
  String? _certPreviewUrl;
  bool _initialized = false;

  void _bootstrap() {
    if (_initialized) return;
    final u = ref.read(authControllerProvider).valueOrNull?.user;
    if (u == null) return;
    _name.text = u.name;
    _phone.text = u.phoneNumber ?? '';
    _bio.text = u.bio ?? '';
    _orgName.text = u.organizationName ?? '';
    _orgAddress.text = u.organizationAddress ?? '';
    _orgMail.text = u.organizationMail ?? '';
    _imageUrl = u.image;
    _avatarPreviewUrl = null;
    _skills
      ..clear()
      ..addAll(u.skills ?? const []);
    _certs
      ..clear()
      ..addAll(u.certificates ?? const []);
    _initialized = true;
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final f = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (f == null) return;
    try {
      final res = await ref
          .read(uploadRemoteDsProvider)
          .uploadFile(filePath: f.path, folder: 'general');
      if (!mounted) return;
      setState(() {
        _imageUrl = res.key;
        _avatarPreviewUrl = res.url;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(userFacingErrorMessage(e))),
      );
    }
  }

  Future<void> _save() async {
    final u = ref.read(authControllerProvider).valueOrNull?.user;
    if (u == null) return;
    final hasCertWithoutImage = _certs.any((c) {
      final key = (c['key'] as String?)?.trim() ?? '';
      return key.isEmpty;
    });
    if (hasCertWithoutImage && mounted) {
      final shouldContinue = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Certificates without image'),
          content: const Text(
            'Some certificates do not have an uploaded image yet. '
            'Do you want to continue saving your profile?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Back'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
      if (shouldContinue != true) {
        return;
      }
    }
    final patch = <String, dynamic>{
      'name': _name.text.trim(),
      if (_phone.text.trim().isNotEmpty) 'phoneNumber': _phone.text.trim(),
      'bio': _bio.text.trim(),
      if (_imageUrl != null && _imageUrl!.isNotEmpty) 'avatar': _imageUrl,
      if (u.isFreelancer) 'skills': _skills,
      if (u.isFreelancer) 'certificates': _certs,
      if (u.isClient && (u.isOrganization ?? false)) ...{
        'organizationName': _orgName.text.trim(),
        'organizationAddress': _orgAddress.text.trim(),
        'organizationMail': _orgMail.text.trim(),
      },
    };
    try {
      await ref.read(editProfileProvider.notifier).save(patch);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(userFacingErrorMessage(e))),
      );
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _bio.dispose();
    _orgName.dispose();
    _orgAddress.dispose();
    _orgMail.dispose();
    _newSkill.dispose();
    _certTitle.dispose();
    _certIssuer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _bootstrap();
    final u = ref.watch(authControllerProvider).valueOrNull?.user;
    final loading = ref.watch(editProfileProvider).isLoading;
    final avatarUrl = _avatarPreviewUrl ?? userImageUrlFromValue(_imageUrl);
    if (u == null) return const AppScaffold(body: SizedBox.shrink());

    return AppScaffold(
      appBar: const AppAppBar(title: 'Edit profile'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.surfaceContainerHigh,
                  backgroundImage: (avatarUrl?.isNotEmpty ?? false)
                      ? NetworkImage(avatarUrl!)
                      : null,
                  child: (avatarUrl?.isEmpty ?? true)
                      ? const Icon(
                          Icons.person,
                          size: 44,
                          color: AppColors.onSurfaceVariant,
                        )
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Material(
                    color: AppColors.primary,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _pickAvatar,
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Gap(AppSpacing.lg),
          AppTextField(label: 'Full name', controller: _name),
          const Gap(AppSpacing.md),
          AppTextField(
            label: 'Phone',
            controller: _phone,
            keyboardType: TextInputType.phone,
          ),
          const Gap(AppSpacing.md),
          AppTextField(label: 'Bio', controller: _bio, maxLines: 4, minLines: 2),
          if (u.isFreelancer) ...[
            const Gap(AppSpacing.lg),
            Text('Skills', style: AppTypography.h3),
            const Gap(AppSpacing.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _skills.length; i++)
                  Chip(
                    label: Text(_skills[i]),
                    onDeleted: () => setState(() => _skills.removeAt(i)),
                  ),
              ],
            ),
            const Gap(AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _newSkill,
                    hint: 'Add a skill',
                    onSubmitted: (_) => _addSkill(),
                  ),
                ),
                const Gap(AppSpacing.sm),
                AppButton.secondary(
                  label: 'Add',
                  onPressed: _addSkill,
                  expand: false,
                ),
              ],
            ),
            const Gap(AppSpacing.lg),
            Row(
              children: [
                Text('Certificates', style: AppTypography.h3),
              ],
            ),
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Title',
              controller: _certTitle,
              hint: 'e.g. Flutter Advanced',
            ),
            const Gap(AppSpacing.md),
            AppTextField(
              label: 'Issuer',
              controller: _certIssuer,
              hint: 'e.g. Google',
            ),
            const Gap(AppSpacing.md),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Issued on'),
              subtitle: Text(DateFormat.yMMMd().format(_certIssuedAt)),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _certIssuedAt,
                  firstDate: DateTime(1970),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => _certIssuedAt = picked);
                }
              },
            ),
            const Gap(AppSpacing.xs),
            Row(
              children: [
                AppButton.secondary(
                  label: _certKey == null ? 'Upload image' : 'Change image',
                  icon: const Icon(Icons.upload_outlined, size: 18),
                  onPressed: _pickCertificateImage,
                  expand: false,
                ),
                const Gap(AppSpacing.sm),
                if (_certKey != null)
                  Text(
                    'Image uploaded',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            if ((_certPreviewUrl?.isNotEmpty ?? false)) ...[
              const Gap(AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  _certPreviewUrl!,
                  width: 88,
                  height: 88,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.broken_image_outlined,
                    size: 40,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const Gap(AppSpacing.sm),
            AppButton.tertiary(
              label: 'Add certificate',
              icon: const Icon(Icons.add, size: 18),
              onPressed: _addCertificate,
            ),
            const Gap(AppSpacing.md),
            for (var i = 0; i < _certs.length; i++) ...[
              Builder(
                builder: (context) {
                  final cert = Map<String, dynamic>.from(_certs[i]);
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
                              if ((cert['issuer'] as String?)?.isNotEmpty ??
                                  false)
                                Text(
                                  hasTitle
                                      ? 'Issuer: ${cert['issuer']}'
                                      : (cert['issuer'] as String?) ?? '',
                                  style: hasTitle
                                      ? null
                                      : AppTypography.bodyMd
                                          .copyWith(fontWeight: FontWeight.w600),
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
                          onPressed: () => setState(() => _certs.removeAt(i)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
          if (u.isClient && (u.isOrganization ?? false)) ...[
            const Gap(AppSpacing.lg),
            Text('Organization', style: AppTypography.h3),
            const Gap(AppSpacing.sm),
            AppTextField(label: 'Organization name', controller: _orgName),
            const Gap(AppSpacing.md),
            AppTextField(label: 'Address', controller: _orgAddress),
            const Gap(AppSpacing.md),
            AppTextField(
              label: 'Email',
              controller: _orgMail,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
          const Gap(AppSpacing.xl),
          AppButton.primary(
            label: 'Save changes',
            loading: loading,
            onPressed: loading ? null : _save,
          ),
        ],
      ),
    );
  }

  void _addSkill() {
    final v = _newSkill.text.trim();
    if (v.isEmpty) return;
    setState(() {
      _skills.add(v);
      _newSkill.clear();
    });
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

  Future<void> _pickCertificateImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (file == null) {
      return;
    }

    try {
      final up = await ref.read(uploadRemoteDsProvider).uploadFile(
            filePath: file.path,
            folder: 'general',
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _certKey = up.key;
        _certPreviewUrl = up.url;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userFacingErrorMessage(e))),
        );
      }
      return;
    }

  }

  Future<void> _addCertificate() async {
    final title = _certTitle.text.trim();
    final issuer = _certIssuer.text.trim();
    if (title.isEmpty || issuer.isEmpty) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add title and issuer')),
      );
      return;
    }

    setState(() {
      _certs.add({
        'title': title,
        if (_certKey != null && _certKey!.isNotEmpty) 'key': _certKey,
        if (_certPreviewUrl != null && _certPreviewUrl!.isNotEmpty)
          'fileUrl': _certPreviewUrl,
        if (_certPreviewUrl != null && _certPreviewUrl!.isNotEmpty)
          'image': _certPreviewUrl,
        'issuer': issuer,
        'issuedAt': _certIssuedAt.toIso8601String(),
      });
      _certTitle.clear();
      _certIssuer.clear();
      _certIssuedAt = DateTime.now();
      _certKey = null;
      _certPreviewUrl = null;
    });
  }
}
