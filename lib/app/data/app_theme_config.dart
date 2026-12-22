import 'package:flutter/material.dart';

import '../../common/theme/app_icons.dart';

@immutable
class AppThemeConfig {
  const AppThemeConfig({
    required this.themeMode,
    required this.useYaruTheme,
    required this.appIcons,
    this.accentOverride,
  });

  final ThemeMode themeMode;
  final bool useYaruTheme;
  final AppIcons appIcons;
  final Color? accentOverride;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppThemeConfig &&
        other.themeMode == themeMode &&
        other.useYaruTheme == useYaruTheme &&
        other.appIcons == appIcons &&
        other.accentOverride == accentOverride;
  }

  @override
  int get hashCode =>
      Object.hash(themeMode, useYaruTheme, appIcons, accentOverride);
}
