import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gtk/gtk.dart';
import 'package:system_theme/system_theme.dart';
import 'package:yaru/yaru.dart';

import '../../common/logging.dart';
import '../../common/view/theme.dart';
import '../../dependencies.dart';
import '../../extensions/platform_x.dart';
import '../../player/service/player_service.dart';
import '../app_init_manager.dart';
import '../app_theme_manager.dart';
import 'musicpod_material_app.dart';

class MusicPod extends ConsumerWidget {
  const MusicPod({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accentOverride = ref.watch(
      appThemeManagerProvider.select((c) => c.accentOverride),
    );

    if (isLinux) {
      return GtkApplication(
        onCommandLine: (args) async {
          try {
            await ref.read(appInitManagerProvider.future);
          } catch (_) {
            return;
          }
          if (di.isRegistered<PlayerService>()) {
            di<PlayerService>().playPath(args.firstOrNull);
          }
        },
        child: YaruTheme(
          builder: (context, yaru, _) {
            final yaruLightFlavor = accentOverride == null
                ? yaru.theme
                : createYaruLightTheme(primaryColor: accentOverride);
            final yaruDarkFlavor = accentOverride == null
                ? yaru.darkTheme
                : createYaruDarkTheme(primaryColor: accentOverride);

            return MusicPodMaterialApp(
              highContrastTheme: yaruHighContrastLight,
              highContrastDarkTheme: yaruHighContrastDark,
              accent: accentOverride,
              yaruLightTheme: yaruLightWithTweaks(yaruLightFlavor),
              yaruDarkTheme: yaruDarkWithTweaks(yaruDarkFlavor),
            );
          },
        ),
      );
    }

    return SystemThemeBuilder(
      builder: (context, systemAccent) =>
          MusicPodMaterialApp(accent: accentOverride ?? systemAccent.accent),
    );
  }
}

final class MusicPodRiverpodObserver extends ProviderObserver {
  const MusicPodRiverpodObserver();

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    Logger.o(
      tag: context.provider.name ?? '${context.provider.runtimeType}',
      created: true,
    );
  }

  @override
  void didDisposeProvider(ProviderObserverContext context) {
    Logger.o(
      tag: context.provider.name ?? '${context.provider.runtimeType}',
      created: false,
    );
  }

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    Logger.e(
      error,
      trace: stackTrace,
      tag: context.provider.name ?? '${context.provider.runtimeType}',
    );
  }
}
