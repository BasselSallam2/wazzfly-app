import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/error/error_display.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/theme/components/app_text_field.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../controllers/auth_controller.dart';

class VerifySignupOtpArgs {
  const VerifySignupOtpArgs({required this.userId, required this.email});
  final String userId;
  final String email;
}

class VerifySignupOtpScreen extends ConsumerStatefulWidget {
  const VerifySignupOtpScreen({super.key, required this.args});

  final VerifySignupOtpArgs args;

  @override
  ConsumerState<VerifySignupOtpScreen> createState() =>
      _VerifySignupOtpScreenState();
}

class _VerifySignupOtpScreenState extends ConsumerState<VerifySignupOtpScreen> {
  final _otp = TextEditingController();
  bool _verifying = false;
  bool _resending = false;
  int _resendCooldown = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _startCooldown(60);
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _resendCooldown = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldown <= 1) {
        timer.cancel();
        setState(() => _resendCooldown = 0);
      } else {
        setState(() => _resendCooldown -= 1);
      }
    });
  }

  Future<void> _verify() async {
    final code = _otp.text.trim();
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the 6-digit code')),
      );
      return;
    }

    setState(() => _verifying = true);
    try {
      await ref.read(authControllerProvider.notifier).verifySignup(
            userId: widget.args.userId,
            otp: code,
          );
      final state = ref.read(authControllerProvider);
      if (state.hasError && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userFacingErrorMessage(state.error))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userFacingErrorMessage(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend() async {
    if (_resendCooldown > 0 || _resending) return;

    setState(() => _resending = true);
    try {
      await ref.read(authControllerProvider.notifier).resendOtp(widget.args.userId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A new code was sent to your email')),
        );
        _startCooldown(60);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userFacingErrorMessage(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authLoading = ref.watch(authControllerProvider).isLoading;

    return AppScaffold(
      appBar: const AppAppBar(title: 'Verify email'),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Check your email', style: AppTypography.h2),
            const Gap(AppSpacing.sm),
            Text(
              'We sent a 6-digit code to ${widget.args.email}. '
              'Enter it below to finish creating your account.',
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const Gap(AppSpacing.xl),
            AppTextField(
              label: 'Verification code',
              controller: _otp,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              onSubmitted: (_) => _verify(),
            ),
            const Gap(AppSpacing.lg),
            AppButton.primary(
              label: 'Verify',
              onPressed: (_verifying || authLoading) ? null : _verify,
              loading: _verifying || authLoading,
            ),
            const Gap(AppSpacing.md),
            TextButton(
              onPressed: (_resendCooldown > 0 || _resending) ? null : _resend,
              child: Text(
                _resendCooldown > 0
                    ? 'Resend code in ${_resendCooldown}s'
                    : _resending
                        ? 'Sending...'
                        : 'Resend code',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
