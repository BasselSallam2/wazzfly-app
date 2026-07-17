import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/storage/prefs.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_shape.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/widgets/app_logo.dart';
import '../../../../../core/widgets/app_scaffold.dart';

class _Slide {
  const _Slide({
    required this.icon,
    required this.title,
    required this.body,
  });
  final IconData icon;
  final String title;
  final String body;
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _ctrl = PageController();
  int _index = 0;

  static const _slides = [
    _Slide(
      icon: Icons.work_outline,
      title: 'Find expert freelancers',
      body:
          'Post a project, hand-pick from talented freelancers, and pay safely with milestone-based escrow.',
    ),
    _Slide(
      icon: Icons.handshake_outlined,
      title: 'Deliver work, get paid',
      body:
          'Browse open projects, deliver milestones, and withdraw your earnings to your bank account.',
    ),
    _Slide(
      icon: Icons.shield_moon_outlined,
      title: 'Secure escrow & support',
      body:
          'Funds are held until milestones are approved. Open a ticket any time and our team will help.',
    ),
  ];

  Future<void> _finish() async {
    await ref.read(prefsProvider).setOnboarded(true);
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const AppLogo(size: 28),
                TextButton(
                  onPressed: _finish,
                  child: Text(
                    'Skip',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                onPageChanged: (i) => setState(() => _index = i),
                itemCount: _slides.length,
                itemBuilder: (ctx, i) {
                  final s = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: AppShape.brXl,
                          ),
                          child: Icon(
                            s.icon,
                            size: 44,
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                        const Gap(AppSpacing.xl),
                        Text(
                          s.title,
                          style: AppTypography.h2,
                          textAlign: TextAlign.center,
                        ),
                        const Gap(AppSpacing.md),
                        Text(
                          s.body,
                          style: AppTypography.bodyMd.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final active = i == _index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 6,
                  width: active ? 24 : 6,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.outlineVariant,
                    borderRadius: AppShape.brFull,
                  ),
                );
              }),
            ),
            const Gap(AppSpacing.lg),
            Row(
              children: [
                if (_index > 0)
                  Expanded(
                    child: AppButton.secondary(
                      label: 'Back',
                      onPressed: () => _ctrl.previousPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      ),
                    ),
                  ),
                if (_index > 0) const Gap(AppSpacing.sm),
                Expanded(
                  child: AppButton.primary(
                    label: _index == _slides.length - 1 ? 'Get started' : 'Next',
                    onPressed: () {
                      if (_index == _slides.length - 1) {
                        _finish();
                      } else {
                        _ctrl.nextPage(
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
