import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podcast_search/podcast_search.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/adaptive_modal.dart';
import '../../common/view/country_auto_complete.dart';
import '../../common/view/icons.dart';
import '../../common/view/language_autocomplete.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/country_x.dart';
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
    final filter = ref.watch(radioDiscoverFilterManagerProvider);

    final valueLabel = switch (filter.mode) {
      RadioDiscoverMode.country => filter.country?.localize(l10n) ?? l10n.all,
      RadioDiscoverMode.tag => filter.tag?.name ?? l10n.all,
      RadioDiscoverMode.language => filter.language?.name ?? l10n.all,
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PopupMenuButton<RadioDiscoverMode>(
          tooltip: filter.mode.localize(l10n),
          icon: Icon(Iconz.list),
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
        ),
        IconButton(
          tooltip: '${filter.mode.localize(l10n)}: $valueLabel',
          icon: Icon(Iconz.globe),
          onPressed: () => AdaptiveModal.show(
            context: context,
            showConfirm: false,
            headerIcon: const SizedBox.shrink(),
            title: Text(filter.mode.localize(l10n)),
            content: const _RadioDiscoverValuePicker(),
          ),
        ),
      ],
    );
  }
}

class _RadioDiscoverValuePicker extends ConsumerWidget {
  const _RadioDiscoverValuePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: A.smallSpacing),
      child: switch (filter.mode) {
        RadioDiscoverMode.country => CountryAutoComplete(
          value: filter.country,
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
            ref.read(radioDiscoverFilterManagerProvider.notifier).setCountry(v);
            ref
                .read(
                  settingsStringManagerProvider(
                    SPKeys.lastCountryCode,
                  ).notifier,
                )
                .set(v?.code);
            Navigator.of(context).pop();
          },
        ),
        RadioDiscoverMode.tag => RadioDiscoverTagPicker(
          onDone: () => Navigator.of(context).pop(),
        ),
        RadioDiscoverMode.language => LanguageAutoComplete(
          value: filter.language,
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
            Navigator.of(context).pop();
          },
        ),
      },
    );
  }
}
