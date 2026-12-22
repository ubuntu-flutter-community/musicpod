import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../common/theme/app_icons.dart';
import '../extensions/platform_x.dart';
import '../player/manager/player_color_manager.dart';
import '../settings/data/shared_preferences_keys.dart';
import '../settings/manager/settings_manager.dart';
import 'app_init_manager.dart';
import 'data/app_theme_config.dart';

part 'app_theme_manager.g.dart';

@riverpod
class AppThemeManager extends _$AppThemeManager {
  @override
  AppThemeConfig build() {
    final isInitialized = ref.watch(appInitManagerProvider).hasValue;
    if (!isInitialized) {
      return AppThemeConfig(
        themeMode: ThemeMode.system,
        useYaruTheme: isLinux,
        appIcons: AppIcons.platformDefault,
      );
    }

    final rawThemeIndex =
        ref.watch(settingsIntManagerProvider(SPKeys.themeIndex)) ?? 0;
    final themeMode =
        ThemeMode.values[rawThemeIndex.clamp(0, ThemeMode.values.length - 1)];

    final useYaruTheme =
        ref.watch(settingsBoolManagerProvider(SPKeys.useYaruTheme)) ?? isLinux;

    final rawIconSetIndex =
        ref.watch(settingsIntManagerProvider(SPKeys.iconSetIndex)) ??
        IconSet.platformDefaultIndex;
    final iconSet =
        IconSet.values[rawIconSetIndex.clamp(0, IconSet.values.length - 1)];

    final playerColor = ref.watch(playerColorManagerProvider);
    final usePlayerColor =
        ref.watch(settingsBoolManagerProvider(SPKeys.usePlayerColor)) ?? true;
    final useCustomThemeColor =
        ref.watch(settingsBoolManagerProvider(SPKeys.useCustomThemeColor)) ??
        false;
    final customThemeColor = ref.watch(
      settingsIntManagerProvider(SPKeys.customThemeColor),
    );

    final Color? accentOverride = playerColor != null && usePlayerColor
        ? playerColor
        : customThemeColor != null && useCustomThemeColor
        ? Color(customThemeColor)
        : null;

    return AppThemeConfig(
      themeMode: themeMode,
      useYaruTheme: useYaruTheme,
      appIcons: AppIcons.fromIconSet(iconSet),
      accentOverride: accentOverride,
    );
  }
}
