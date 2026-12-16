import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musicpod/common/view/common_widgets.dart';
import 'package:musicpod/common/view/header_bar.dart';
import 'package:musicpod/common/view/theme.dart';
import 'package:musicpod/common/view/ui_constants.dart';
import 'package:musicpod/dependencies.dart';
import 'package:musicpod/l10n/app_localizations.dart';
import 'package:musicpod/settings/service/settings_service.dart';
import 'package:musicpod/settings/view/theme_section.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaru/yaru.dart';

void main() {
  setUp(() async {
    await GetIt.I.reset();
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    di.registerSingleton<SettingsService>(
      SettingsService(sharedPreferences: sp),
    );
  });

  tearDown(() async {
    await GetIt.I.reset();
  });

  testWidgets('Switching between Phoenix and Yaru themes animates cleanly', (
    tester,
  ) async {
    const color = kMusicPodDefaultColor;
    final phoenixLight = applyChineseFontToTheme(theme: lightBaseTheme(color));
    final phoenixDark = applyChineseFontToTheme(theme: lightDarkTheme(color));
    final yaruLight = yaruLightWithTweaks(
      createYaruLightTheme(primaryColor: color),
    )!;
    final yaruDark = yaruDarkWithTweaks(
      createYaruDarkTheme(primaryColor: color),
    )!;

    final useYaru = ValueNotifier<bool>(false);
    final themeMode = ValueNotifier<ThemeMode>(ThemeMode.dark);

    await tester.pumpWidget(
      ProviderScope(
        child: ValueListenableBuilder<bool>(
          valueListenable: useYaru,
          builder: (context, isYaru, _) => ValueListenableBuilder<ThemeMode>(
            valueListenable: themeMode,
            builder: (context, mode, _) => MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              themeMode: mode,
              theme: isYaru ? yaruLight : phoenixLight,
              darkTheme: isYaru ? yaruDark : phoenixDark,
              home: Scaffold(
                appBar: const HeaderBar(),
                body: ListView(
                  children: [
                    CommonSwitch(
                      value: isYaru,
                      onChanged: (v) => useYaru.value = v,
                    ),
                    CommonCheckBox(value: isYaru, onChanged: (_) {}),
                    const ThemeSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Switch Phoenix -> Yaru
    useYaru.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    // Switch Dark -> Light
    themeMode.value = ThemeMode.light;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    // Switch Yaru -> Phoenix
    useYaru.value = false;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    // Switch Light -> Dark
    themeMode.value = ThemeMode.dark;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
  });
}
