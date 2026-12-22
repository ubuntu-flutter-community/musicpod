import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../common/theme/app_dimens.dart';
import '../common/theme/app_icons.dart';
import '../common/view/ui_constants.dart';
import '../l10n/app_localizations.dart';
import 'navigator_state_x.dart';
import 'theme_data_x.dart';

extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  ThemeData get theme => Theme.of(this);
  bool get isYaruTheme => theme.isYaru;
  AppIcons get icons => theme.icons;
  ColorScheme get colorScheme => theme.colorScheme;
  TextTheme get textTheme => theme.textTheme;
  double get buttonRadius => A.buttonRadius;
  double get buttonHeight => theme.buttonTheme.height;

  Size get mediaQuerySize => MediaQuery.sizeOf(this);
  bool get isPortrait => MediaQuery.orientationOf(this) == Orientation.portrait;
  bool get isAndroidGestureNavigationEnabled {
    final value = MediaQuery.of(this).systemGestureInsets.bottom;
    return value < 48.0 && value != 0.0;
  }

  bool get compactBottomPlayer =>
      mediaQuerySize.width <= kMasterDetailBreakPoint + 110;

  bool get showMasterPanel => mediaQuerySize.width > kMasterDetailBreakPoint;

  NavigatorState get navigator => Navigator.of(this);
  Future<T?> teleport<T extends Object?>(
    Widget Function(BuildContext) builder,
  ) => navigator.teleport(builder);
  bool canPop() => navigator.canPop();
  void pop<T extends Object?>([T? result]) => navigator.pop(result);
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> toast(
    Widget content, {
    Duration duration = const Duration(seconds: 12),
    SnackBarAction? action,
    bool clear = true,
    bool showCloseIcon = false,
    double? actionOverflowThreshold,
    Color? backgroundColor,
    double? elevation,
    EdgeInsetsGeometry? margin,
    EdgeInsetsGeometry? padding,
    double? width,
    ShapeBorder? shape,
    HitTestBehavior? hitTestBehavior,
    SnackBarBehavior behavior = SnackBarBehavior.floating,
    Color? closeIconColor,
    bool? persist,
    Animation<double>? animation,
    void Function()? onVisible,
    DismissDirection? dismissDirection,
    Clip clipBehavior = Clip.hardEdge,
  }) {
    final messenger = ScaffoldMessenger.of(this);
    if (clear) {
      messenger.clearSnackBars();
    }
    final String? textToCopy = switch (content) {
      Text(data: final text?) => text,
      Text(textSpan: final span?) => span.toPlainText(),
      _ => null,
    };
    SnackBarAction? effectiveAction = action;
    if (effectiveAction == null &&
        kDebugMode &&
        textToCopy != null &&
        textToCopy.isNotEmpty) {
      String label = '📋';
      try {
        label = l10n.copyToClipBoard;
      } catch (_) {}
      effectiveAction = SnackBarAction(
        label: label,
        onPressed: () => Clipboard.setData(ClipboardData(text: textToCopy)),
      );
    }
    return messenger.showSnackBar(
      SnackBar(
        content: content,
        duration: duration,
        action: effectiveAction,
        showCloseIcon: showCloseIcon,
        actionOverflowThreshold: actionOverflowThreshold ?? 0.65,
        backgroundColor: backgroundColor,
        elevation: elevation,
        margin: margin,
        padding: padding,
        width: width,
        shape: shape,
        hitTestBehavior: hitTestBehavior,
        behavior: behavior,
        closeIconColor: closeIconColor,
        persist: persist,
        animation: animation,
        onVisible: onVisible,
        dismissDirection: dismissDirection,
        clipBehavior: clipBehavior,
      ),
    );
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> errorToast(
    String text, {
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) => toast(
    Text(text, style: TextStyle(color: colorScheme.onError)),
    duration: duration,
    backgroundColor: colorScheme.error,
    showCloseIcon: true,
    closeIconColor: colorScheme.onError,
    action: action == null
        ? null
        : SnackBarAction(
            label: action.label,
            textColor: colorScheme.onError,
            onPressed: action.onPressed,
            backgroundColor: colorScheme.error,
          ),
  );

  void clearToasts() => ScaffoldMessenger.of(this).clearSnackBars();

  Future<T?> dialog<T>(
    WidgetBuilder builder, {
    bool barrierDismissible = true,
    Color? barrierColor,
    String? barrierLabel,
    bool useSafeArea = true,
    bool useRootNavigator = true,
    RouteSettings? routeSettings,
    Offset? anchorPoint,
    TraversalEdgeBehavior? traversalEdgeBehavior,
    bool fullscreenDialog = false,
    bool? requestFocus,
    AnimationStyle? animationStyle,
  }) => showDialog<T>(
    context: this,
    builder: builder,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useSafeArea: useSafeArea,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    anchorPoint: anchorPoint,
    traversalEdgeBehavior: traversalEdgeBehavior,
    fullscreenDialog: fullscreenDialog,
    requestFocus: requestFocus,
    animationStyle: animationStyle,
  );

  Future<T?> bottomSheet<T>(
    WidgetBuilder builder, {

    Color? backgroundColor,
    String? barrierLabel,
    double? elevation,
    ShapeBorder? shape,
    Clip? clipBehavior,
    BoxConstraints? constraints,
    Color? barrierColor,
    bool isScrollControlled = false,
    double? scrollControlDisabledMaxHeightRatio,
    bool useRootNavigator = false,
    bool isDismissible = true,
    bool enableDrag = true,
    bool? showDragHandle,
    bool useSafeArea = false,
    RouteSettings? routeSettings,
    AnimationController? transitionAnimationController,
    Offset? anchorPoint,
    AnimationStyle? sheetAnimationStyle,
    bool? requestFocus,
  }) => showModalBottomSheet<T>(
    context: this,
    builder: builder,
    backgroundColor: backgroundColor,
    barrierLabel: barrierLabel,
    elevation: elevation,
    shape: shape,
    clipBehavior: clipBehavior,
    constraints: constraints,
    barrierColor: barrierColor,
    isScrollControlled: isScrollControlled,
    useRootNavigator: useRootNavigator,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    showDragHandle: showDragHandle,
    useSafeArea: useSafeArea,
    routeSettings: routeSettings,
    transitionAnimationController: transitionAnimationController,
    anchorPoint: anchorPoint,
    sheetAnimationStyle: sheetAnimationStyle,
    requestFocus: requestFocus,
  );
}

final List<Locale> supportedLocales = {
  const Locale('en'), // make sure 'en' comes first (#216)
  ...List.of(AppLocalizations.supportedLocales)..remove(const Locale('en')),
}.toList();
