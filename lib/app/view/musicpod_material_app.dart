import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:yaru/yaru.dart';

import '../../common/theme/app_colors.dart';
import '../../common/theme/app_icons.dart';
import '../../common/theme/app_theme.dart';
import '../../common/theme/yaru_theme_tweaks.dart';
import '../../common/view/error_page.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/theme_data_x.dart';
import '../../l10n/app_localizations.dart';
import '../app_config.dart';
import '../app_init_manager.dart';
import '../app_theme_manager.dart';
import '../routing_manager.dart';
import 'mouse_and_keyboard_command_wrapper.dart';
import 'splash_screen.dart';

class MusicPodMaterialApp extends ConsumerStatefulWidget {
  const MusicPodMaterialApp({super.key, this.yaruTheme, this.systemAccent});

  final YaruThemeData? yaruTheme;
  final Color? systemAccent;

  @override
  ConsumerState<MusicPodMaterialApp> createState() =>
      _MusicPodMaterialAppState();
}

class _MusicPodMaterialAppState extends ConsumerState<MusicPodMaterialApp> {
  late final GoRouter _splashRouter = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink())],
  );

  @override
  void dispose() {
    _splashRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initState = ref.watch(appInitManagerProvider);
    final isInitialized = initState.hasValue;
    final themeConfig = ref.watch(appThemeManagerProvider);
    final appIcons = themeConfig.appIcons;
    final yaru = widget.yaruTheme;
    final hasAccentOverride = themeConfig.accentOverride != null;
    final color =
        themeConfig.accentOverride ??
        widget.systemAccent ??
        yaru?.theme.colorScheme.primary ??
        AppColors.defaultAccent;

    final theme = _resolveTheme(
      yaruOverride: hasAccentOverride ? null : yaruWithTweaks(yaru?.theme),
      useYaruTheme: themeConfig.useYaruTheme,
      appIcons: appIcons,
      color: color,
      brightness: Brightness.light,
    );
    final darkTheme = _resolveTheme(
      yaruOverride: hasAccentOverride ? null : yaruWithTweaks(yaru?.darkTheme),
      useYaruTheme: themeConfig.useYaruTheme,
      appIcons: appIcons,
      color: color,
      brightness: Brightness.dark,
    );

    final routerConfig = isInitialized
        ? ref.watch(routingManagerProvider.notifier).router
        : _splashRouter;

    return MaterialApp.router(
      routerConfig: routerConfig,
      debugShowCheckedModeBanner: false,
      themeMode: themeConfig.themeMode,
      highContrastTheme: yaru != null
          ? yaruHighContrastLight.withAppIcons(appIcons)
          : null,
      highContrastDarkTheme: yaru != null
          ? yaruHighContrastDark.withAppIcons(appIcons)
          : null,
      theme: theme,
      darkTheme: darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: supportedLocales,
      onGenerateTitle: (context) => AppConfig.appTitle,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.mouse,
          PointerDeviceKind.touch,
          PointerDeviceKind.stylus,
          PointerDeviceKind.unknown,
          PointerDeviceKind.trackpad,
        },
      ),
      builder: (context, child) => initState.when(
        data: (_) => MouseAndKeyboardCommandWrapper(
          child: child ?? const SizedBox.shrink(),
        ),
        loading: () => const SplashScreen(),
        error: (error, stackTrace) => SplashScreen(
          body: ErrorBody(
            error: error,
            stackTrace: stackTrace,
            onRetry: () => ref.read(appInitManagerProvider.notifier).retry(),
            addQuitButton: true,
          ),
        ),
      ),
    );
  }
}

ThemeData? _resolveTheme({
  required ThemeData? yaruOverride,
  required bool useYaruTheme,
  required AppIcons appIcons,
  required Color color,
  required Brightness brightness,
}) {
  final isDark = brightness == Brightness.dark;
  final resolved = useYaruTheme
      ? yaruOverride ??
            yaruWithTweaks(
              isDark
                  ? createYaruDarkTheme(primaryColor: color)
                  : createYaruLightTheme(primaryColor: color),
            )
      : (isDark
            ? phoenixTheme(color: color).darkTheme
            : phoenixTheme(color: color).lightTheme);
  if (resolved == null) return null;
  return applyChineseFontToTheme(theme: resolved).withAppIcons(appIcons);
}
