import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:yaru/yaru.dart';

import '../../common/theme/app_icons.dart';
import '../../common/view/error_page.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../l10n/app_localizations.dart';
import '../app_config.dart';
import '../app_init_manager.dart';
import '../app_theme_manager.dart';
import '../routing_manager.dart';
import 'mouse_and_keyboard_command_wrapper.dart';
import 'splash_screen.dart';

class MusicPodMaterialApp extends ConsumerStatefulWidget {
  const MusicPodMaterialApp({
    super.key,
    this.yaruLightTheme,
    this.yaruDarkTheme,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.accent,
  });

  final ThemeData? yaruLightTheme;
  final ThemeData? yaruDarkTheme;
  final ThemeData? highContrastTheme;
  final ThemeData? highContrastDarkTheme;
  final Color? accent;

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
    final useYaruTheme = themeConfig.useYaruTheme;
    final appIcons = themeConfig.appIcons;
    final color = widget.accent ?? kMusicPodDefaultColor;

    ThemeData? withAppIcons(ThemeData? base) => base?.copyWith(
      extensions: [
        ...base.extensions.values.where((e) => e is! AppIcons),
        appIcons,
      ],
    );

    final theTheme = withAppIcons(
      (useYaruTheme ? widget.yaruLightTheme : null) ??
          (useYaruTheme
              ? yaruLightWithTweaks(createYaruLightTheme(primaryColor: color))
              : isLinux
              ? lightBaseTheme(color)
              : applyChineseFontToTheme(theme: lightBaseTheme(color))),
    );
    final theDarkTheme = withAppIcons(
      (useYaruTheme ? widget.yaruDarkTheme : null) ??
          (useYaruTheme
              ? yaruDarkWithTweaks(createYaruDarkTheme(primaryColor: color))
              : isLinux
              ? lightDarkTheme(color)
              : applyChineseFontToTheme(theme: lightDarkTheme(color))),
    );

    final routerConfig = isInitialized
        ? ref.watch(routingManagerProvider.notifier).router
        : _splashRouter;

    return MaterialApp.router(
      routerConfig: routerConfig,
      debugShowCheckedModeBanner: false,
      themeMode: themeConfig.themeMode,
      highContrastTheme: withAppIcons(widget.highContrastTheme),
      highContrastDarkTheme: withAppIcons(widget.highContrastDarkTheme),
      // TODO: pin down why we need to apply the emoji font on Linux, and if we can do it in a cleaner way
      // because this causes heavy lags if used on Windows and MacOS
      // In Windows this trick does not work unless we include a 20 MB Special windows font...
      theme: isLinux
          ? theTheme?.copyWith(textTheme: textThemeWithEmojis(theTheme))
          : theTheme,
      darkTheme: isLinux
          ? theDarkTheme?.copyWith(textTheme: textThemeWithEmojis(theDarkTheme))
          : theDarkTheme,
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
