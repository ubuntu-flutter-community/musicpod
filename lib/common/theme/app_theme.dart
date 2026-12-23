import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../extensions/color_scheme_x.dart';
import '../../extensions/color_x.dart';
import '../view/custom_track_shape.dart';
import 'app_colors.dart';
import 'app_dimens.dart';

bool get _isMobile =>
    !kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isFuchsia);

typedef ThemePair = ({ThemeData lightTheme, ThemeData darkTheme});

@immutable
class AppThemeStyle extends ThemeExtension<AppThemeStyle> {
  const AppThemeStyle({required this.isYaru});

  const AppThemeStyle.phoenix() : isYaru = false;

  const AppThemeStyle.yaru() : isYaru = true;

  final bool isYaru;

  @override
  AppThemeStyle copyWith({bool? isYaru}) =>
      AppThemeStyle(isYaru: isYaru ?? this.isYaru);

  @override
  AppThemeStyle lerp(AppThemeStyle? other, double t) {
    if (other is! AppThemeStyle) return this;
    return t < 0.5 ? this : other;
  }
}

final _darkBase = _isMobile
    ? AppColors.darkBaseMobile
    : AppColors.darkBaseDesktop;

final _darkMenuBase = _isMobile
    ? AppColors.darkMenuBaseMobile
    : AppColors.darkMenuBaseDesktop;

final _buttonHeight = _isMobile ? A.mobileButtonHeight : A.desktopButtonHeight;
final _buttonRadius = _buttonHeight / 2;
final _iconSize = _isMobile ? A.mobileIconSize : A.iconSize;

ThemePair phoenixTheme({
  required Color color,
  double? buttonRadius,
  double? buttonHeight,
}) {
  final darkScheme = _darkScheme(color);
  final lightScheme = _lightScheme(color);

  return (
    lightTheme: _phoenixTheme(
      colorScheme: lightScheme,
      buttonHeight: buttonHeight,
      buttonRadius: buttonRadius,
    ),
    darkTheme: _phoenixTheme(
      colorScheme: darkScheme,
      buttonHeight: buttonHeight,
      buttonRadius: buttonRadius,
    ),
  );
}

const appPageTransitionsTheme = PageTransitionsTheme(
  builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
);

ThemeData _phoenixTheme({
  required ColorScheme colorScheme,
  double? buttonRadius,
  double? buttonHeight,
}) {
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(buttonRadius ?? _buttonRadius),
  );

  final buttonSize = Size(
    buttonHeight ?? _buttonHeight,
    buttonHeight ?? _buttonHeight,
  );

  return ThemeData(
    extensions: const [AppThemeStyle.phoenix()],
    pageTransitionsTheme: appPageTransitionsTheme,
    iconTheme: IconThemeData(size: _iconSize, color: colorScheme.onSurface),
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.surface,
    splashFactory: NoSplash.splashFactory,
    dividerColor: _dividerColor(colorScheme),
    cardColor: _cardColor(colorScheme),
    menuTheme: _menuTheme(colorScheme),
    popupMenuTheme: _popupMenuTheme(colorScheme),
    dialogTheme: _dialogTheme(colorScheme),
    dropdownMenuTheme: _dropdownMenuTheme(colorScheme),
    sliderTheme: _sliderTheme(colorScheme),
    dividerTheme: _dividerTheme(colorScheme),
    progressIndicatorTheme: _progressIndicatorTheme(colorScheme),
    switchTheme: _switchTheme(colorScheme),
    checkboxTheme: _checkBoxTheme(colorScheme),
    floatingActionButtonTheme: _floatingActionButtonTheme(colorScheme),
    elevatedButtonTheme: _elevatedButtonTheme(
      colorScheme: colorScheme,
      buttonShape: buttonShape,
      buttonSize: buttonSize,
    ),
    outlinedButtonTheme: _outlinedButtonTheme(
      colorScheme: colorScheme,
      buttonShape: buttonShape,
      buttonSize: buttonSize,
    ),
    filledButtonTheme: _filledButtonTheme(
      colorScheme: colorScheme,
      buttonShape: buttonShape,
      buttonSize: buttonSize,
    ),
    textButtonTheme: _textButtonThemeData(
      colorScheme: colorScheme,
      buttonShape: buttonShape,
      buttonSize: buttonSize,
    ),
    iconButtonTheme: _iconButtonTheme(
      colorScheme: colorScheme,
      buttonSize: buttonSize,
    ),
    navigationRailTheme: _naviRailTheme(colorScheme),
    navigationBarTheme: _naviBarTheme(colorScheme),
    appBarTheme: _appBarTheme(colorScheme),
    snackBarTheme: _snackBarThemeData(colorScheme),
    cardTheme: _cardTheme(colorScheme),
    drawerTheme: _drawerTheme(colorScheme),
    inputDecorationTheme: createInputDecorationTheme(colorScheme),
    chipTheme: _createChipTheme(colorScheme),
    listTileTheme: _createListTileTheme(colorScheme),
    bottomSheetTheme: _createBottomSheetTheme(colorScheme),
  );
}

ChipThemeData _createChipTheme(ColorScheme colorScheme) => ChipThemeData(
  color: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) {
      return colorScheme.inverseSurface;
    }
    if (states.contains(WidgetState.hovered)) {
      return colorScheme.onSurface.withValues(alpha: 0.2);
    }
    return colorScheme.onSurface.withValues(alpha: 0.1);
  }),
  side: BorderSide.none,
  padding: const EdgeInsets.symmetric(
    horizontal: A.compactSpacing,
    vertical: A.mediumSpacing,
  ),
  labelPadding: const EdgeInsets.symmetric(horizontal: A.tinySpacing),
  labelStyle: TextStyle(
    color: colorScheme.onSurface,
    fontWeight: FontWeight.normal,
    height: 1.0,
    leadingDistribution: TextLeadingDistribution.even,
  ),
  secondaryLabelStyle: TextStyle(
    color: colorScheme.onInverseSurface,
    fontWeight: FontWeight.w500,
    height: 1.0,
    leadingDistribution: TextLeadingDistribution.even,
  ),
  checkmarkColor: colorScheme.onInverseSurface,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(A.buttonRadius),
  ),
);

BottomSheetThemeData _createBottomSheetTheme(ColorScheme colorScheme) =>
    BottomSheetThemeData(
      elevation: 3,
      modalBackgroundColor: _menuBg(colorScheme),
      backgroundColor: _menuBg(colorScheme),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(A.themeContainerRadius),
          topLeft: Radius.circular(A.themeContainerRadius),
        ),
        side: colorScheme.isLight
            ? BorderSide.none
            : BorderSide(color: Colors.white.withValues(alpha: 0.05)),
      ),
    );

ColorScheme _darkScheme(Color color) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: color,
    brightness: Brightness.dark,
    surfaceTint: _darkBase,
    inverseSurface: AppColors.lightBase,
    onInverseSurface: _darkBase,
    surface: _darkBase,
    outline: _darkBase.scale(lightness: 0.28),
  );
  return colorScheme.copyWith(
    onSurface: colorScheme.onSurface.scale(saturation: -1),
    onSurfaceVariant: colorScheme.onSurfaceVariant.scale(saturation: -1),
  );
}

ColorScheme _lightScheme(Color color) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: color,
    brightness: Brightness.light,
    surface: AppColors.lightBase,
    surfaceTint: AppColors.lightBase,
    inverseSurface: _darkBase,
    onInverseSurface: AppColors.lightBase,
    outline: Colors.white.scale(lightness: -0.3),
  );
  return colorScheme.copyWith(
    onSurface: colorScheme.onSurface.scale(saturation: -1),
    onSurfaceVariant: colorScheme.onSurfaceVariant.scale(saturation: -1),
  );
}

DividerThemeData _dividerTheme(ColorScheme colorScheme) => DividerThemeData(
  color: _dividerColor(colorScheme),
  space: 1.0,
  thickness: 1.0,
);

Color _dividerColor(ColorScheme colorScheme) {
  return colorScheme.outline.scale(lightness: colorScheme.isLight ? 0.3 : -0.4);
}

DialogThemeData _dialogTheme(ColorScheme colorScheme) {
  final bgColor = _menuBg(colorScheme);
  return DialogThemeData(
    backgroundColor: bgColor,
    surfaceTintColor: bgColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(A.themeContainerRadius),
      side: colorScheme.isLight
          ? BorderSide.none
          : BorderSide(color: Colors.white.withValues(alpha: 0.2)),
    ),
  );
}

CardThemeData _cardTheme(ColorScheme colorScheme) {
  return CardThemeData(color: _cardColor(colorScheme), elevation: 0);
}

Color _cardColor(ColorScheme colorScheme) {
  return colorScheme.surface.scale(
    lightness: _isMobile
        ? (colorScheme.isLight ? -0.06 : 0.08)
        : (colorScheme.isLight ? -0.06 : 0.05),
  );
}

PopupMenuThemeData _popupMenuTheme(ColorScheme colorScheme) {
  final bgColor = _menuBg(colorScheme);
  return PopupMenuThemeData(
    color: bgColor,
    surfaceTintColor: bgColor,
    shape: OutlineInputBorder(
      borderRadius: BorderRadius.circular(A.themeContainerRadius),
      borderSide: BorderSide(
        color: colorScheme.onSurface.withValues(
          alpha: colorScheme.isLight ? 0.3 : 0.2,
        ),
        width: 1,
      ),
    ),
  );
}

MenuStyle _menuStyle(ColorScheme colorScheme) {
  final bgColor = _menuBg(colorScheme);

  return MenuStyle(
    surfaceTintColor: WidgetStateColor.resolveWith((states) => bgColor),
    shape: WidgetStateProperty.resolveWith(
      (states) => RoundedRectangleBorder(
        side: BorderSide(
          color: colorScheme.onSurface.withValues(
            alpha: colorScheme.isLight ? 0.3 : 0.2,
          ),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(A.menuRadius),
      ),
    ),
    side: WidgetStateBorderSide.resolveWith(
      (states) => BorderSide(
        color: colorScheme.onSurface.withValues(
          alpha: colorScheme.isLight ? 0.3 : 0.2,
        ),
        width: 1,
      ),
    ),
    elevation: WidgetStateProperty.resolveWith((states) => 1),
    backgroundColor: WidgetStateProperty.resolveWith((states) => bgColor),
  );
}

Color _menuBg(ColorScheme colorScheme) =>
    colorScheme.isLight ? AppColors.lightBase : _darkMenuBase;

MenuThemeData _menuTheme(ColorScheme colorScheme) {
  return MenuThemeData(style: _menuStyle(colorScheme));
}

DropdownMenuThemeData _dropdownMenuTheme(ColorScheme colorScheme) {
  return DropdownMenuThemeData(menuStyle: _menuStyle(colorScheme));
}

SliderThemeData _sliderTheme(ColorScheme colorScheme) {
  return SliderThemeData(
    overlayShape: const RoundSliderOverlayShape(overlayRadius: 13),
    overlayColor: colorScheme.primary.withValues(
      alpha: colorScheme.isLight ? 0.4 : 0.7,
    ),
    inactiveTrackColor: colorScheme.primary.withValues(alpha: 0.5),
    trackShape: CustomTrackShape(),
  );
}

InputDecorationTheme createInputDecorationTheme(
  ColorScheme colorScheme, {
  Color? fillColor,
  TextStyle? textStyle,
}) {
  final effectiveFill =
      fillColor ??
      colorScheme.surface.scale(lightness: colorScheme.isLight ? -0.07 : 0.03);
  final defaultBorder = _inputBorder(colorScheme: colorScheme);
  final focusedBorder = _inputBorder(
    colorScheme: colorScheme,
    state: WidgetState.focused,
  );
  return InputDecorationTheme(
    isDense: !_isMobile,
    filled: true,
    fillColor: effectiveFill,
    hoverColor: effectiveFill.scale(lightness: 0.1),
    suffixIconConstraints: BoxConstraints(
      maxHeight: _isMobile ? kToolbarHeight : A.titleBarItemHeight,
    ),
    contentPadding: _isMobile
        ? const EdgeInsets.only(
            top: A.defaultSpacing,
            bottom: 0,
            left: A.mediumPlusSpacing,
            right: A.mediumPlusSpacing,
          )
        : const EdgeInsets.symmetric(
            horizontal: A.mediumPlusSpacing,
            vertical: A.mediumSpacing,
          ),
    border: defaultBorder,
    enabledBorder: defaultBorder,
    errorBorder: defaultBorder,
    disabledBorder: defaultBorder,
    focusedBorder: focusedBorder,
    focusedErrorBorder: focusedBorder,
    helperStyle: _isMobile ? null : textStyle,
    hintStyle: _isMobile ? null : textStyle,
    labelStyle: _isMobile ? null : textStyle,
  );
}

OutlineInputBorder _inputBorder({
  required ColorScheme colorScheme,
  WidgetState? state,
}) {
  return OutlineInputBorder(
    borderSide: BorderSide(
      width: switch (state) {
        WidgetState.focused => 2,
        _ => 1.0,
      },
      color: switch (state) {
        WidgetState.focused => colorScheme.primary,
        WidgetState.hovered => colorScheme.primary,
        _ => colorScheme.outline.scale(
          lightness: colorScheme.isLight ? 0 : 0.1,
        ),
      },
    ),
    borderRadius: const BorderRadius.all(
      Radius.circular(A.inputDecorationRadius),
    ),
  );
}

SwitchThemeData _switchTheme(ColorScheme colorScheme) {
  return SwitchThemeData(
    trackOutlineColor: WidgetStateColor.resolveWith(
      (states) => switch (states.toList()) {
        [WidgetState.disabled] ||
        [
          WidgetState.disabled,
          WidgetState.selected,
        ] => colorScheme.onSurface.withValues(alpha: 0.3),
        _ => colorScheme.primary,
      },
    ),
    thumbColor: WidgetStateProperty.resolveWith(
      (states) => _getSwitchThumbColor(states, colorScheme),
    ),
    trackColor: WidgetStateProperty.resolveWith(
      (states) => _getSwitchTrackColor(states, colorScheme),
    ),
  );
}

Color _getSwitchThumbColor(Set<WidgetState> states, ColorScheme colorScheme) {
  if (states.contains(WidgetState.disabled)) {
    return colorScheme.onSurface.withValues(alpha: 0.5);
  } else {
    return colorScheme.isLight ? colorScheme.primary : colorScheme.primaryFixed;
  }
}

Color _getSwitchTrackColor(Set<WidgetState> states, ColorScheme colorScheme) {
  return switch (states.toList()) {
    [WidgetState.disabled] || [WidgetState.disabled, WidgetState.selected] =>
      colorScheme.onSurface.withValues(alpha: 0.3),
    [WidgetState.hovered] => Colors.transparent,
    [] => colorScheme.surface,
    _ => colorScheme.primaryContainer,
  };
}

CheckboxThemeData _checkBoxTheme(ColorScheme colorScheme) {
  return CheckboxThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
  );
}

ProgressIndicatorThemeData _progressIndicatorTheme(ColorScheme colorScheme) {
  return ProgressIndicatorThemeData(
    circularTrackColor: colorScheme.primary.withValues(alpha: 0.4),
    linearTrackColor: colorScheme.primary.withValues(alpha: 0.4),
  );
}

FloatingActionButtonThemeData _floatingActionButtonTheme(
  ColorScheme colorScheme,
) {
  const elevation = 1.0;
  return FloatingActionButtonThemeData(
    elevation: elevation,
    focusElevation: elevation,
    hoverElevation: elevation,
    disabledElevation: elevation,
    highlightElevation: elevation,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
  );
}

ElevatedButtonThemeData _elevatedButtonTheme({
  required ColorScheme colorScheme,
  required Size buttonSize,
  required RoundedRectangleBorder buttonShape,
}) {
  return ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      shape: buttonShape,
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.primary.contrastColor,
      minimumSize: buttonSize,
    ),
  );
}

OutlinedButtonThemeData _outlinedButtonTheme({
  required ColorScheme colorScheme,
  required Size buttonSize,
  required RoundedRectangleBorder buttonShape,
}) {
  return OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      shape: buttonShape,
      minimumSize: buttonSize,
      backgroundColor: colorScheme.primary.withValues(alpha: 0.03),
      side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.4)),
    ),
  );
}

FilledButtonThemeData _filledButtonTheme({
  required ColorScheme colorScheme,
  required Size buttonSize,
  required RoundedRectangleBorder buttonShape,
}) {
  return FilledButtonThemeData(
    style: FilledButton.styleFrom(shape: buttonShape, minimumSize: buttonSize),
  );
}

TextButtonThemeData _textButtonThemeData({
  required ColorScheme colorScheme,
  required Size buttonSize,
  required RoundedRectangleBorder buttonShape,
}) {
  return TextButtonThemeData(
    style: TextButton.styleFrom(shape: buttonShape, minimumSize: buttonSize),
  );
}

IconButtonThemeData _iconButtonTheme({
  required ColorScheme colorScheme,
  required Size buttonSize,
}) {
  return IconButtonThemeData(
    style:
        IconButton.styleFrom(
          minimumSize: buttonSize,
          maximumSize: buttonSize,
          padding: buttonSize.height < A.mobileButtonHeight
              ? EdgeInsets.zero
              : null,
          visualDensity: buttonSize.height < A.mobileButtonHeight
              ? VisualDensity.compact
              : null,
        ).copyWith(
          iconSize: WidgetStatePropertyAll(_iconSize),
          iconColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? colorScheme.onSurface.withValues(alpha: 0.7)
                : colorScheme.onSurface,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? colorScheme.onSurface.withValues(alpha: 0.1)
                : Colors.transparent,
          ),
        ),
  );
}

NavigationRailThemeData _naviRailTheme(ColorScheme colorScheme) {
  return NavigationRailThemeData(indicatorColor: _indicatorColor(colorScheme));
}

NavigationBarThemeData _naviBarTheme(ColorScheme colorScheme) {
  return NavigationBarThemeData(
    indicatorColor: _indicatorColor(colorScheme),
    backgroundColor: colorScheme.surface,
  );
}

Color _indicatorColor(ColorScheme colorScheme) =>
    _dividerColor(colorScheme).withValues(alpha: 0.8);

AppBarTheme _appBarTheme(ColorScheme colorScheme) {
  return AppBarTheme(
    backgroundColor: colorScheme.surface,
    surfaceTintColor: colorScheme.surface,
  );
}

DrawerThemeData _drawerTheme(ColorScheme colorScheme) {
  return DrawerThemeData(
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadiusDirectional.only(
        topEnd: Radius.circular(A.themeContainerRadius),
        bottomEnd: Radius.circular(A.themeContainerRadius),
      ),
      side: colorScheme.isLight
          ? BorderSide.none
          : BorderSide(color: _dividerColor(colorScheme)),
    ),
    backgroundColor: colorScheme.surface,
  );
}

SnackBarThemeData _snackBarThemeData(ColorScheme colorScheme) {
  return SnackBarThemeData(
    backgroundColor: colorScheme.inverseSurface,
    behavior: SnackBarBehavior.floating,
    actionTextColor: colorScheme.primary.scale(
      saturation: 0.5,
      lightness: colorScheme.isLight ? 0.2 : -0.5,
    ),
  );
}

ListTileThemeData _createListTileTheme(ColorScheme colorScheme) {
  final isHighContrast = [
    Colors.black,
    Colors.white,
  ].contains(colorScheme.primary);

  return ListTileThemeData(
    selectedColor: isHighContrast
        ? colorScheme.onInverseSurface
        : colorScheme.onSurface,
    iconColor: colorScheme.onSurface.withValues(alpha: 0.8),
    selectedTileColor: isHighContrast
        ? colorScheme.inverseSurface
        : colorScheme.onSurface.withValues(
            alpha: colorScheme.brightness == Brightness.dark ? 0.035 : 0.04,
          ),
    minVerticalPadding: 6,
    visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(A.inputDecorationRadius)),
      side: BorderSide.none,
    ),
  );
}
