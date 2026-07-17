import 'package:flutter/material.dart';

class AppShape {
  AppShape._();

  static const double rSm = 4;
  static const double rMd = 8;
  static const double rLg = 12;
  static const double rXl = 16;
  static const double rFull = 999;

  static BorderRadius brSm = BorderRadius.circular(rSm);
  static BorderRadius brMd = BorderRadius.circular(rMd);
  static BorderRadius brLg = BorderRadius.circular(rLg);
  static BorderRadius brXl = BorderRadius.circular(rXl);
  static BorderRadius brFull = BorderRadius.circular(rFull);

  static RoundedRectangleBorder roundedSm = RoundedRectangleBorder(
    borderRadius: brSm,
  );
  static RoundedRectangleBorder roundedMd = RoundedRectangleBorder(
    borderRadius: brMd,
  );
  static RoundedRectangleBorder roundedLg = RoundedRectangleBorder(
    borderRadius: brLg,
  );
}

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> level1 = [
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 12,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> level2 = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 24,
      offset: Offset(0, 4),
    ),
  ];
}
