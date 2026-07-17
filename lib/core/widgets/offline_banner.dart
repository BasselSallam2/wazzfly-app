import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key, required this.child});
  final Widget child;

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  bool _offline = false;
  late final Stream<List<ConnectivityResult>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = Connectivity().onConnectivityChanged;
    _check();
  }

  Future<void> _check() async {
    final res = await Connectivity().checkConnectivity();
    if (!mounted) return;
    setState(() => _offline = res.every((e) => e == ConnectivityResult.none));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ConnectivityResult>>(
      stream: _stream,
      builder: (ctx, snap) {
        final list = snap.data;
        final offline = list != null && list.every((e) => e == ConnectivityResult.none);
        if (offline != _offline) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _offline = offline);
          });
        }
        return Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: _offline ? 28 : 0,
              color: AppColors.warningContainer,
              alignment: Alignment.center,
              child: _offline
                  ? Text(
                      'You are offline',
                      style: AppTypography.labelSm.copyWith(color: AppColors.warning),
                    )
                  : null,
            ),
            Expanded(child: widget.child),
          ],
        );
      },
    );
  }
}
