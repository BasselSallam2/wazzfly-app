import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/country_codes.dart';
import '../../../../../core/error/error_display.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/theme/components/app_country_dropdown.dart';
import '../../../../../core/theme/components/app_text_field.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../data/dtos/auth_dtos.dart';
import '../../controllers/auth_controller.dart';
import '../verify_signup_otp/verify_signup_otp_screen.dart';

class RegisterClientScreen extends ConsumerStatefulWidget {
  const RegisterClientScreen({super.key});

  @override
  ConsumerState<RegisterClientScreen> createState() =>
      _RegisterClientScreenState();
}

class _RegisterClientScreenState extends ConsumerState<RegisterClientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _dob = TextEditingController();
  String _countryCode = kDefaultCountryCode;
  bool _isOrg = false;
  final _orgName = TextEditingController();
  final _orgAddress = TextEditingController();
  final _orgMail = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _dob.dispose();
    _orgName.dispose();
    _orgAddress.dispose();
    _orgMail.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(now.year - 80),
      lastDate: DateTime(now.year - 16),
    );
    if (picked != null) {
      _dob.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      final body = RegisterClientRequest(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        phoneNumber: _phone.text.trim(),
        dateOfBirth: _dob.text,
        country: _countryCode,
        isOrganization: _isOrg,
        organizationName: _isOrg ? _orgName.text.trim() : null,
        organizationAddress: _isOrg ? _orgAddress.text.trim() : null,
        organizationMail: _isOrg ? _orgMail.text.trim() : null,
      );
      final pending = await ref
          .read(authControllerProvider.notifier)
          .registerClient(body);
      if (!mounted) return;
      await context.push(
        '/register/verify-otp',
        extra: VerifySignupOtpArgs(
          userId: pending.userId,
          email: pending.email,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userFacingErrorMessage(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = _submitting;

    return AppScaffold(
      appBar: const AppAppBar(title: 'Sign up as Client/Company'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Full name',
                controller: _name,
                textInputAction: TextInputAction.next,
                validator: (v) => v!.trim().isEmpty ? 'Required' : null,
              ),
              const Gap(AppSpacing.md),
              AppTextField(
                label: 'Email',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    !v!.contains('@') ? 'Enter a valid email' : null,
              ),
              const Gap(AppSpacing.md),
              AppPasswordField(
                label: 'Password',
                controller: _password,
                validator: (v) =>
                    (v == null || v.length < 6) ? 'Min. 6 characters' : null,
              ),
              const Gap(AppSpacing.md),
              AppTextField(
                label: 'Phone number',
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    v!.trim().length < 6 ? 'Enter a valid phone' : null,
              ),
              const Gap(AppSpacing.md),
              AppCountryDropdown(
                value: _countryCode,
                onChanged: (c) => setState(() => _countryCode = c),
              ),
              const Gap(AppSpacing.md),
              AppTextField(
                label: 'Date of birth',
                controller: _dob,
                hint: 'YYYY-MM-DD',
                suffix: IconButton(
                  icon: const Icon(Icons.calendar_today_outlined),
                  onPressed: _pickDob,
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const Gap(AppSpacing.lg),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _isOrg,
                onChanged: (v) => setState(() => _isOrg = v),
                title: Text(
                  'Register as organization',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                subtitle: Text(
                  'Add your organization details for invoices and contracts.',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              if (_isOrg) ...[
                const Gap(AppSpacing.sm),
                AppTextField(
                  label: 'Organization name',
                  controller: _orgName,
                  validator: (v) =>
                      _isOrg && v!.trim().isEmpty ? 'Required' : null,
                ),
                const Gap(AppSpacing.md),
                AppTextField(
                  label: 'Organization address',
                  controller: _orgAddress,
                  validator: (v) =>
                      _isOrg && v!.trim().isEmpty ? 'Required' : null,
                ),
                const Gap(AppSpacing.md),
                AppTextField(
                  label: 'Organization email',
                  controller: _orgMail,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => _isOrg && !v!.contains('@')
                      ? 'Enter a valid email'
                      : null,
                ),
              ],
              const Gap(AppSpacing.xl),
              AppButton.primary(
                label: 'Create account',
                onPressed: loading ? null : _submit,
                loading: loading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
