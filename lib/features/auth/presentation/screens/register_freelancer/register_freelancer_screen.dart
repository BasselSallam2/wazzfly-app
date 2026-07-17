import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/country_codes.dart';
import '../../../../../core/error/error_display.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/theme/components/app_country_dropdown.dart';
import '../../../../../core/theme/components/app_text_field.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../data/dtos/auth_dtos.dart';
import '../../controllers/auth_controller.dart';
import '../verify_signup_otp/verify_signup_otp_screen.dart';

class RegisterFreelancerScreen extends ConsumerStatefulWidget {
  const RegisterFreelancerScreen({super.key});

  @override
  ConsumerState<RegisterFreelancerScreen> createState() =>
      _RegisterFreelancerScreenState();
}

class _RegisterFreelancerScreenState
    extends ConsumerState<RegisterFreelancerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _dob = TextEditingController();
  String _countryCode = kDefaultCountryCode;
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _dob.dispose();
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
      final pending = await ref
          .read(authControllerProvider.notifier)
          .registerFreelancer(
            RegisterFreelancerRequest(
              name: _name.text.trim(),
              email: _email.text.trim(),
              password: _password.text,
              phoneNumber: _phone.text.trim(),
              dateOfBirth: _dob.text,
              country: _countryCode,
            ),
          );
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
      appBar: const AppAppBar(title: 'Sign up as Freelancer'),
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
