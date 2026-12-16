import 'package:flutter/material.dart';

import '../common/theme/app_colors.dart';

extension ColorSchemeX on ColorScheme {
  bool get isDark => brightness == Brightness.dark;

  bool get isLight => brightness == Brightness.light;

  bool get isHighContrast =>
      const [Colors.black, Colors.white].contains(primary);

  Color get success => AppColors.success;

  Color get warning => AppColors.warning;

  Color get link => isLight ? AppColors.lightLink : AppColors.darkLink;

  Color get inverseLink => isLight ? AppColors.darkLink : AppColors.lightLink;
}
