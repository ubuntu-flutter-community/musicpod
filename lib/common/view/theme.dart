// ignore_for_file: deprecated_member_use

import 'package:chinese_font_library/chinese_font_library.dart';
import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/color_scheme_x.dart';
import '../../extensions/color_x.dart';
import '../../extensions/platform_x.dart';
import '../../extensions/theme_data_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_theme.dart';
import 'icons.dart';
import 'ui_constants.dart';

ThemeData? yaruDarkWithTweaks(ThemeData? darkTheme) {
  if (darkTheme == null) return null;
  final mergedTextTheme = darkTheme.textTheme
      .merge(createTextTheme(darkTheme.colorScheme.onSurface))
      .useSystemChineseFont(Brightness.dark);
  return darkTheme.copyWith(
    extensions: [...darkTheme.extensions.values, const AppThemeStyle.yaru()],
    textTheme: mergedTextTheme,
    listTileTheme: ListTileThemeData(
      iconColor: darkTheme.listTileTheme.iconColor,
      textColor: darkTheme.listTileTheme.textColor,
      selectedColor: darkTheme.listTileTheme.selectedColor,
      selectedTileColor: darkTheme.listTileTheme.selectedTileColor,
      tileColor: darkTheme.listTileTheme.tileColor,
      shape: darkTheme.listTileTheme.shape,
      contentPadding: darkTheme.listTileTheme.contentPadding,
      minVerticalPadding: darkTheme.listTileTheme.minVerticalPadding,
      visualDensity: darkTheme.listTileTheme.visualDensity,
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) => Icon(Iconz.goBack),
    ),
    scaffoldBackgroundColor: darkTheme.scaffoldBackgroundColor.scale(
      lightness: -0.35,
    ),
    dividerColor: yaruFixDarkDividerColor,
    dividerTheme: const DividerThemeData(
      color: yaruFixDarkDividerColor,
      space: 1.0,
      thickness: 0.0,
    ),
    cardColor: darkTheme.cardColor.scale(lightness: -0.2),
    iconButtonTheme: iconButtonTheme(darkTheme),
  );
}

const fallbackFonts = ['NotoColorEmoji'];

ThemeData? yaruLightWithTweaks(ThemeData? theme) {
  if (theme == null) return null;
  final mergedTextTheme = theme.textTheme
      .merge(createTextTheme(theme.colorScheme.onSurface))
      .useSystemChineseFont(Brightness.light);
  return theme.copyWith(
    extensions: [...theme.extensions.values, const AppThemeStyle.yaru()],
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
      backButtonIconBuilder: (context) => Icon(Iconz.goBack),
    ),
    iconButtonTheme: iconButtonTheme(theme),
  );
}

ThemeData lightBaseTheme(Color color) =>
    phoenixTheme(color: color).lightTheme.copyWith(
      cardTheme: phoenixTheme(
        color: color,
      ).lightTheme.cardTheme.copyWith(elevation: 0),
    );

ThemeData lightDarkTheme(Color color) =>
    phoenixTheme(color: color).darkTheme.copyWith(
      cardTheme: phoenixTheme(
        color: color,
      ).darkTheme.cardTheme.copyWith(elevation: 0),
    );

TextTheme textThemeWithEmojis(ThemeData theme) => theme.textTheme.copyWith(
  bodySmall: theme.textTheme.bodySmall?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.bodySmall?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
  bodyMedium: theme.textTheme.bodyMedium?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.bodyMedium?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
  bodyLarge: theme.textTheme.bodyLarge?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.bodyLarge?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
  labelSmall: theme.textTheme.labelSmall?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.labelSmall?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
  labelMedium: theme.textTheme.labelMedium?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.labelMedium?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
  labelLarge: theme.textTheme.labelLarge?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.labelLarge?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
  headlineSmall: theme.textTheme.headlineSmall?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.headlineSmall?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
  headlineMedium: theme.textTheme.headlineMedium?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.headlineMedium?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
  headlineLarge: theme.textTheme.headlineLarge?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.headlineLarge?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
  titleSmall: theme.textTheme.titleSmall?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.titleSmall?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
  titleMedium: theme.textTheme.titleMedium?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.titleMedium?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
  titleLarge: theme.textTheme.titleLarge?.copyWith(
    fontFamilyFallback: [
      ...?theme.textTheme.titleLarge?.fontFamilyFallback,
      ...fallbackFonts,
    ],
  ),
);

IconButtonThemeData iconButtonTheme(ThemeData? data) {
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

const yaruFixDarkDividerColor = AppColors.yaruFixDarkDivider;

const alphabetColors = {
  'A': Colors.red,
  'B': Colors.orange,
  'C': Colors.yellow,
  'D': Colors.green,
  'E': Colors.teal,
  'F': Colors.blue,
  'G': Colors.indigo,
  'H': Colors.purple,
  'I': Colors.pink,
  'J': Colors.deepOrange,
  'K': Colors.deepPurple,
  'L': Colors.cyan,
  'M': Colors.lightGreen,
  'N': Colors.lime,
  'O': Colors.amber,
  'P': Colors.brown,
  'Q': Colors.blueAccent,
  'R': Colors.blueGrey,
  'S': Colors.lightGreenAccent,
  'T': Colors.greenAccent,
  'U': Colors.pinkAccent,
  'V': Colors.purpleAccent,
  'W': Colors.amberAccent,
  'X': Colors.indigoAccent,
  'Y': Colors.cyanAccent,
  'Z': Colors.deepOrangeAccent,
};

Color getAlphabetColor(String text, [Color fallBackColor = Colors.black]) {
  final letter = text.isEmpty ? null : text[0];
  return alphabetColors[letter?.toUpperCase()] ?? fallBackColor;
}

double get searchBarWidth =>
    isMobile ? kMobileSearchBarWidth : kDesktopSearchBarWidth;

double getSearchBarBorderRadius(bool useYaruTheme) =>
    useYaruTheme ? A.buttonRadius : 100;

InputDecoration createMaterialDecoration({
  required ColorScheme colorScheme,
  TextStyle? style,
  bool isDense = false,
  bool filled = true,
  OutlineInputBorder? border,
  Color? fillColor,
  EdgeInsets? contentPadding,
  String? hintText,
  Widget? suffixIcon,
  Widget? prefixIcon,
}) {
  final outlineInputBorder =
      border ??
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(100),
        borderSide: BorderSide(width: 1, color: colorScheme.outline),
      );
  return InputDecoration(
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    suffixIconConstraints: BoxConstraints(
      maxHeight: isMobile ? kToolbarHeight : A.titleBarItemHeight,
    ),
    hintText: hintText,
    fillColor: fillColor,
    filled: filled,
    contentPadding: isMobile
        ? const EdgeInsets.only(top: 16, bottom: 0, left: 15, right: 15)
        : contentPadding ??
              const EdgeInsets.only(top: 10, bottom: 10, left: 15, right: 15),
    border: outlineInputBorder,
    errorBorder: outlineInputBorder,
    enabledBorder: outlineInputBorder,
    focusedBorder: outlineInputBorder.copyWith(
      borderSide: BorderSide(color: colorScheme.primary, width: 2),
    ),
    disabledBorder: outlineInputBorder,
    focusedErrorBorder: outlineInputBorder,
    helperStyle: isMobile ? null : style,
    hintStyle: isMobile ? null : style,
    labelStyle: isMobile ? null : style,
    isDense: isMobile ? false : isDense,
  );
}

InputDecoration createYaruDecoration({
  required ThemeData theme,
  TextStyle? style,
  Color? fillColor,
  EdgeInsets? contentPadding,
  String? hintText,
  OutlineInputBorder? border,
  Widget? suffixIcon,
  Widget? prefixIcon,
}) {
  final fill = theme.inputDecorationTheme.fillColor;

  final textStyle =
      style ?? const TextStyle(fontSize: 14, fontWeight: FontWeight.normal);

  return InputDecoration(
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    hintText: hintText,
    filled: true,
    fillColor: fillColor ?? fill,
    hoverColor: (fillColor ?? fill)?.scale(lightness: 0.1),
    border: border,
    errorBorder: border,
    enabledBorder: border,
    focusedBorder: border,
    disabledBorder: border,
    focusedErrorBorder: border,
    isDense: true,
    contentPadding:
        contentPadding ??
        const EdgeInsets.symmetric(horizontal: 15, vertical: 10.5),
    helperStyle: textStyle,
    hintStyle: textStyle,
    labelStyle: textStyle,
  );
}

double get sideBarImageSize => 38;

double getLikeButtonWidth(bool useYaruTheme) => useYaruTheme ? 62 : 70;

double get progressStrokeWidth => 3.0;

double getSmallAvatarButtonRadius(bool useYaruTheme) =>
    (useYaruTheme
        ? A.titleBarItemHeight
        : isMobile
        ? 50
        : 38) /
    2;

double getBigAvatarButtonRadius(bool useYaruTheme) => useYaruTheme
    ? 22
    : isMobile
    ? 35
    : 23;

ButtonStyle translucentIconButtonStyle(ColorScheme colorScheme) =>
    IconButton.styleFrom(
      shape: const CircleBorder(),
      backgroundColor: colorScheme.outline.withAlpha(80),
      foregroundColor: colorScheme.onSurface,
      hoverColor: colorScheme.primary.withAlpha(80),
      focusColor: colorScheme.primary.withAlpha(80),
    );

ButtonStyle tonedIconButtonStyle(ColorScheme colorScheme) =>
    IconButton.styleFrom(
      shape: const CircleBorder(),
      backgroundColor: colorScheme.outline.scale(
        lightness: colorScheme.isLight ? 0.4 : -0.1,
      ),
      foregroundColor: colorScheme.primary,
      hoverColor: colorScheme.primary.withAlpha(80),
      focusColor: colorScheme.primary.withAlpha(80),
    );

EdgeInsets get filterPanelPadding =>
    EdgeInsets.only(top: isMobile ? 10 : 0, bottom: 10);

double get chipHeight => isMobile ? 40 : 34.0;

EdgeInsets get audioTilePadding => kAudioTilePadding;

SliverGridDelegate get audioCardGridDelegate =>
    isMobile ? kAudioCardMobileGridDelegate : kAudioCardGridDelegate;

SliverGridDelegate get diskGridDelegate => kDiskGridDelegate;

EdgeInsets get appBarSingleActionSpacing => isMacOS
    ? const EdgeInsets.only(right: 5, left: 5)
    : EdgeInsets.only(right: 10, left: isMobile ? 0 : kLargestSpace);

EdgeInsets get mainPageIconPadding => kMainPageIconPadding;

EdgeInsets getCountryPillPadding(bool useYaruTheme) => useYaruTheme
    ? const EdgeInsets.only(bottom: 9, top: 9, right: 15, left: 15)
    : const EdgeInsets.only(top: 11, bottom: 11, left: 15, right: 15);

double getInputHeight() => isMobile ? 40 : 36;

double get audioCardDimension =>
    isMobile ? kMobileAudioCardDimension : kAudioCardDimension;

double get bottomPlayerDefaultHeight => isMobile ? 90.0 : 90.0;

double get navigationBarHeight => bottomPlayerDefaultHeight;

double? get bottomPlayerPageGap => isMobile
    ? bottomPlayerDefaultHeight + navigationBarHeight + kLargestSpace
    : null;

EdgeInsets get playerTopControlsPadding =>
    EdgeInsets.only(right: isMacOS ? kSmallestSpace : kMediumSpace);

NavigationBarThemeData navigationBarTheme({required ThemeData theme}) =>
    theme.navigationBarTheme.copyWith(
      iconTheme: WidgetStatePropertyAll(
        theme.iconTheme.copyWith(size: 18, applyTextScaling: true),
      ),
    );

List<Widget> space({
  double widthGap = kSmallestSpace,
  double heightGap = kSmallestSpace,
  required Iterable<Widget> children,
  bool expandAll = false,
}) => children
    .expand((item) sync* {
      yield SizedBox(width: widthGap, height: heightGap);
      if (expandAll) {
        yield Expanded(child: item);
      } else {
        yield item;
      }
    })
    .skip(1)
    .toList();

TextTheme createTextTheme(Color textColor) {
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

ButtonStyle getTextFieldSuffixStyle(BuildContext context, bool isLast) =>
    IconButton.styleFrom(
      fixedSize: Size.square(context.buttonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: isLast
            ? BorderRadius.only(
                topRight: Radius.circular(context.buttonRadius),
                bottomRight: Radius.circular(context.buttonRadius),
              )
            : BorderRadius.zero,
      ),
    );

ButtonStyle getTextFieldPrefixStyle(BuildContext context, int index) =>
    IconButton.styleFrom(
      fixedSize: Size.square(context.buttonHeight),
      shape: RoundedRectangleBorder(
        borderRadius: index == 0
            ? BorderRadius.only(
                topLeft: Radius.circular(context.buttonRadius),
                bottomLeft: Radius.circular(context.buttonRadius),
              )
            : BorderRadius.zero,
      ),
    );

class _TextStyle extends TextStyle {
  const _TextStyle({super.fontSize, super.fontWeight, required this.textColor})
    : super(fontFamily: 'CupertinoSystemText', color: textColor);
  final Color textColor;
}

ThemeData applyChineseFontToTheme({required ThemeData theme}) {
  return theme.copyWith(
    textTheme: theme.textTheme.useSystemChineseFont(theme.brightness),
    primaryTextTheme: theme.primaryTextTheme.useSystemChineseFont(
      Brightness.light,
    ),
  );
}

Color blendColor(Color baseColor, Color blendColor, double amount) {
  return Color.fromARGB(
    (baseColor.alpha * (1 - amount) + blendColor.alpha * amount).round(),
    (baseColor.red * (1 - amount) + blendColor.red * amount).round(),
    (baseColor.green * (1 - amount) + blendColor.green * amount).round(),
    (baseColor.blue * (1 - amount) + blendColor.blue * amount).round(),
  );
}

Color getPlayerBg(
  ThemeData theme,
  Color? playerAccent, {
  double blendAmount = 0.3,
  double saturation = -0.5,
}) {
  final colorScheme = theme.colorScheme;
  final isLight = colorScheme.isLight;
  final bgBaseColor = isLight ? colorScheme.surface : Colors.black;
  final accent =
      playerAccent?.scale(saturation: saturation) ?? theme.colorScheme.primary;

  return blendColor(bgBaseColor, accent, blendAmount);
}

Color getPlayerIconColor(ThemeData theme) {
  final colorScheme = theme.colorScheme;
  final isLight = colorScheme.isLight;

  if (isLight) {
    return colorScheme.onSurface;
  } else {
    return Colors.white;
  }
}

TextStyle? getPlayerLyricsTextStyle({
  required ThemeData theme,
  int? index,
  int? selectedIndex,
}) {
  return theme.textTheme.bodyLarge?.copyWith(
    fontSize: selectedIndex != null && selectedIndex == index ? 18 : 15,
    fontWeight: index == null
        ? null
        : selectedIndex == index
        ? FontWeight.bold
        : FontWeight.w300,
    color: index == null
        ? theme.colorScheme.onSurface
        : selectedIndex == index
        ? theme.contrastyPrimary
        : null,
  );
}

TextStyle dialogSubtitleTextStyle(ColorScheme colorScheme) =>
    TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 16);

TextStyle dialogTitleTextStyle(ColorScheme colorScheme) => TextStyle(
  color: colorScheme.onSurface,
  fontSize: 18,
  fontWeight: FontWeight.bold,
);
