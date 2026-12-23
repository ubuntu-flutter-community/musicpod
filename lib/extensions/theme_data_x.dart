import 'package:flutter/material.dart';

import '../common/theme/app_icons.dart';
import '../common/theme/app_theme.dart';
import 'color_x.dart';

extension ThemeDataX on ThemeData {
  bool get isLight => brightness == Brightness.light;
  bool get isYaru => extension<AppThemeStyle>()?.isYaru ?? false;
  AppIcons get icons => extension<AppIcons>() ?? AppIcons.platformDefault;
  ThemeData withAppIcons(AppIcons appIcons) => copyWith(
    extensions: [...extensions.values.where((e) => e is! AppIcons), appIcons],
  );
  Color get contrastyPrimary =>
      colorScheme.primary.scale(lightness: isLight ? -0.3 : 0.3, saturation: 1);

  TextStyle? get pageHeaderStyle => textTheme.headlineLarge?.copyWith(
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.proportional,
    fontSize: 25,
    color: colorScheme.onSurface.withValues(alpha: 0.9),
  );

  TextStyle? get pageHeaderDescription =>
      textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500);

  TextStyle get pageHeaderSubtitleStyle =>
      textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500) ??
      const TextStyle(fontSize: 14, fontWeight: FontWeight.w500);
}
