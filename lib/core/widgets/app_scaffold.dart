import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'branded_background.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.padding,
    this.safeArea = true,
    this.background,
    this.resizeToAvoidBottomInset,
    this.showBrandedBackground = true,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final EdgeInsetsGeometry? padding;
  final bool safeArea;
  final Color? background;
  final bool? resizeToAvoidBottomInset;
  final bool showBrandedBackground;

  @override
  Widget build(BuildContext context) {
    Widget content = body;
    if (padding != null) content = Padding(padding: padding!, child: content);
    if (safeArea) content = SafeArea(child: content);

    content = BrandedBackground(
      showWatermark: showBrandedBackground,
      child: content,
    );

    return Scaffold(
      backgroundColor: background ?? AppColors.background,
      appBar: appBar,
      body: content,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
  }
}
