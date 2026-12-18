import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podcast_search/podcast_search.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/country_auto_complete.dart';
import '../../common/view/icons.dart';
import '../../common/view/language_autocomplete.dart';
import '../../common/view/theme.dart';
import '../../extensions/build_context_x.dart';
import '../../radio/data/radio_discover_filter.dart';
import '../../radio/manager/radio_discover_manager.dart';
import '../../radio/view/radio_discover_tag_picker.dart';
import '../../settings/data/shared_preferences_keys.dart';
import '../../settings/manager/settings_manager.dart';

class DiscoverRadioFilterControls extends ConsumerWidget {
  const DiscoverRadioFilterControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = context.theme;
    final filter = ref.watch(radioDiscoverFilterManagerProvider);
    final favCountryCodes =
        ref.watch(settingsStringListManagerProvider(SPKeys.favCountryCodes)) ??
        const [];
    final favLanguageCodes =
        ref.watch(settingsStringListManagerProvider(SPKeys.favLanguageCodes)) ??
        const [];

    final sortedCountries = [
      ...Country.values.where((c) => favCountryCodes.contains(c.code)),
      ...Country.values.where((c) => !favCountryCodes.contains(c.code)),
    ];

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(A.buttonRadius),
      borderSide: BorderSide(color: theme.dividerColor),
    );
    final inputHeight = getInputHeight();

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: A.smallSpacing,
      children: [
        PopupMenuButton<RadioDiscoverMode>(
          tooltip: l10n.discover,
          initialValue: filter.mode,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(A.menuRadius),
          ),
          onSelected: (mode) => ref
              .read(radioDiscoverFilterManagerProvider.notifier)
              .setMode(mode),
          itemBuilder: (context) => [
            for (final mode in RadioDiscoverMode.values)
              CheckedPopupMenuItem<RadioDiscoverMode>(
                value: mode,
                checked: mode == filter.mode,
                child: Text(mode.localize(l10n)),
              ),
          ],
          child: Container(
            height: inputHeight,
            padding: const EdgeInsets.symmetric(horizontal: A.compactSpacing),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(A.buttonRadius),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: A.tinySpacing,
              children: [
                Text(
                  filter.mode.localize(l10n),
                  style: context.textTheme.labelLarge,
                ),
                Icon(Iconz.dropdown, size: A.iconSize),
              ],
            ),
          ),
        ),
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: A.filterInputWidth),
            child: switch (filter.mode) {
              RadioDiscoverMode.country => CountryAutoComplete(
                value: filter.country,
                border: inputBorder,
                countries: sortedCountries,
                favs: favCountryCodes.toSet(),
                addFav: (v) {
                  if (v == null) return;
                  ref
                      .read(
                        settingsStringListManagerProvider(
                          SPKeys.favCountryCodes,
                        ).notifier,
                      )
                      .add(v.code);
                },
                removeFav: (v) {
                  if (v == null) return;
                  ref
                      .read(
                        settingsStringListManagerProvider(
                          SPKeys.favCountryCodes,
                        ).notifier,
                      )
                      .remove(v.code);
                },
                onSelected: (v) {
                  ref
                      .read(radioDiscoverFilterManagerProvider.notifier)
                      .setCountry(v);
                  ref
                      .read(
                        settingsStringManagerProvider(
                          SPKeys.lastCountryCode,
                        ).notifier,
                      )
                      .set(v?.code);
                },
              ),
              RadioDiscoverMode.tag => RadioDiscoverTagPicker(
                width: A.filterInputWidth,
                border: inputBorder,
              ),
              RadioDiscoverMode.language => LanguageAutoComplete(
                value: filter.language,
                width: A.filterInputWidth,
                border: inputBorder,
                favs: favLanguageCodes.toSet(),
                addFav: (v) {
                  if (v == null) return;
                  ref
                      .read(
                        settingsStringListManagerProvider(
                          SPKeys.favLanguageCodes,
                        ).notifier,
                      )
                      .add(v.isoCode);
                },
                removeFav: (v) {
                  if (v == null) return;
                  ref
                      .read(
                        settingsStringListManagerProvider(
                          SPKeys.favLanguageCodes,
                        ).notifier,
                      )
                      .remove(v.isoCode);
                },
                onSelected: (v) {
                  ref
                      .read(radioDiscoverFilterManagerProvider.notifier)
                      .setLanguage(v);
                  ref
                      .read(
                        settingsStringManagerProvider(
                          SPKeys.lastLanguageCode,
                        ).notifier,
                      )
                      .set(v?.isoCode);
                },
              ),
            },
          ),
        ),
      ],
    );
  }
}
