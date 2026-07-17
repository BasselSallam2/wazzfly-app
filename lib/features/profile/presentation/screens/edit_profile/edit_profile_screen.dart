import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../../core/error/error_display.dart';
import '../../../../../core/util/remote_media_url.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../upload/presentation/upload_provider.dart';
import '../../controllers/profile_providers.dart';
import 'widgets/edit_profile_avatar.dart';
import 'widgets/edit_profile_basic_fields.dart';
import 'widgets/edit_profile_certificate_form.dart';
import 'widgets/edit_profile_certificate_list.dart';
import 'widgets/edit_profile_organization_section.dart';
import 'widgets/edit_profile_skills_section.dart';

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
          EditProfileAvatar(avatarUrl: avatarUrl, onPickAvatar: _pickAvatar),
          const Gap(AppSpacing.lg),
          EditProfileBasicFields(
            nameController: _name,
            phoneController: _phone,
            bioController: _bio,
          ),
          if (u.isFreelancer) ...[
            const Gap(AppSpacing.lg),
            EditProfileSkillsSection(
              skills: _skills,
              newSkillController: _newSkill,
              onAddSkill: _addSkill,
              onRemoveSkill: (i) => setState(() => _skills.removeAt(i)),
            ),
            const Gap(AppSpacing.lg),
            EditProfileCertificateForm(
              titleController: _certTitle,
              issuerController: _certIssuer,
              issuedAt: _certIssuedAt,
              onIssuedAtChanged: (d) => setState(() => _certIssuedAt = d),
              certKey: _certKey,
              certPreviewUrl: _certPreviewUrl,
              onPickImage: _pickCertificateImage,
              onAdd: _addCertificate,
            ),
            const Gap(AppSpacing.md),
            EditProfileCertificateList(
              certificates: _certs,
              onRemove: (i) => setState(() => _certs.removeAt(i)),
            ),
          ],
          if (u.isClient && (u.isOrganization ?? false)) ...[
            const Gap(AppSpacing.lg),
            EditProfileOrganizationSection(
              nameController: _orgName,
              addressController: _orgAddress,
              mailController: _orgMail,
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
