import 'package:chinese_font_library/chinese_font_library.dart';
import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/color_x.dart';
import '../../extensions/theme_data_x.dart';
import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_theme.dart';

ThemeData? yaruWithTweaks(ThemeData? theme) {
  if (theme == null) return null;
  final isDark = !theme.isLight;
  final mergedTextTheme = theme.textTheme.merge(
    _createTextTheme(theme.colorScheme.onSurface),
  );
  return theme.copyWith(
    extensions: [...theme.extensions.values, const AppThemeStyle.yaru()],
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        ...theme.pageTransitionsTheme.builders,
        TargetPlatform.android: const FadeForwardsPageTransitionsBuilder(),
      },
    ),
    textTheme: mergedTextTheme,
    listTileTheme: ListTileThemeData(
      iconColor: theme.listTileTheme.iconColor,
      textColor: theme.listTileTheme.textColor,
      selectedColor: theme.listTileTheme.selectedColor,
      selectedTileColor: theme.listTileTheme.selectedTileColor,
      tileColor: theme.listTileTheme.tileColor,
      shape: theme.listTileTheme.shape,
      contentPadding: theme.listTileTheme.contentPadding,
      minVerticalPadding: theme.listTileTheme.minVerticalPadding,
      visualDensity: theme.listTileTheme.visualDensity,
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) => Icon(context.icons.goBack),
    ),
    scaffoldBackgroundColor: isDark
        ? theme.scaffoldBackgroundColor.scale(lightness: -0.35)
        : null,
    dividerColor: isDark ? AppColors.yaruFixDarkDivider : null,
    dividerTheme: isDark
        ? const DividerThemeData(
            color: AppColors.yaruFixDarkDivider,
            space: 1.0,
            thickness: 0.0,
          )
        : null,
    cardColor: isDark ? theme.cardColor.scale(lightness: -0.2) : null,
    iconButtonTheme: _iconButtonTheme(theme),
    inputDecorationTheme: createInputDecorationTheme(
      theme.colorScheme,
      fillColor: theme.inputDecorationTheme.fillColor,
      textStyle: mergedTextTheme.bodyMedium,
    ),
  );
}

ThemeData applyChineseFontToTheme({required ThemeData theme}) {
  return theme.copyWith(
    textTheme: theme.textTheme.useSystemChineseFont(theme.brightness),
    primaryTextTheme: theme.primaryTextTheme.useSystemChineseFont(
      theme.brightness,
    ),
  );
}

IconButtonThemeData _iconButtonTheme(ThemeData? data) {
  return IconButtonThemeData(
    style: data?.iconButtonTheme.style?.copyWith(
      iconSize: const WidgetStatePropertyAll(A.iconSize),
      iconColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? data.disabledColor
            : data.colorScheme.onSurface,
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? data.colorScheme.onSurface.withValues(alpha: 0.1)
            : Colors.transparent,
      ),
    ),
  );
}

TextTheme _createTextTheme(Color textColor) {
  return TextTheme(
    displayLarge: _TextStyle(
      fontSize: 96,
      fontWeight: FontWeight.w300,
      textColor: textColor,
    ),
    displayMedium: _TextStyle(
      fontSize: 60,
      fontWeight: FontWeight.w300,
      textColor: textColor,
    ),
    displaySmall: _TextStyle(
      fontSize: 48,
      fontWeight: FontWeight.normal,
      textColor: textColor,
    ),
    headlineLarge: _TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.normal,
      textColor: textColor,
    ),
    headlineMedium: _TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.normal,
      textColor: textColor,
    ),
    headlineSmall: _TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.normal,
      textColor: textColor,
    ),
    titleLarge: _TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w500,
      textColor: textColor,
    ),
    titleMedium: _TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.normal,
      textColor: textColor,
    ),
    titleSmall: _TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      textColor: textColor,
    ),
    bodyLarge: _TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.normal,
      textColor: textColor,
    ),
    bodyMedium: _TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      textColor: textColor,
    ),
    bodySmall: _TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.normal,
      textColor: textColor,
    ),
    labelLarge: _TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      textColor: textColor,
    ),
    labelMedium: _TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.normal,
      textColor: textColor,
    ),
    labelSmall: _TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.normal,
      textColor: textColor,
    ),
  );
}

class _TextStyle extends TextStyle {
  const _TextStyle({super.fontSize, super.fontWeight, required this.textColor})
    : super(fontFamily: 'CupertinoSystemText', color: textColor);
  final Color textColor;
}
