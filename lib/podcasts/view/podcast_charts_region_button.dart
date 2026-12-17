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
import '../../settings/data/shared_preferences_keys.dart';
import '../../settings/manager/settings_manager.dart';
import '../manager/podcast_charts_manager.dart';

class PodcastChartsRegionButton extends ConsumerWidget {
  const PodcastChartsRegionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final usePodcastIndex =
        ref.watch(settingsBoolManagerProvider(SPKeys.usePodcastIndex)) ?? false;
    final country = ref.watch(
      podcastChartsFilterManagerProvider.select((f) => f.country),
    );
    final language = ref.watch(
      podcastChartsFilterManagerProvider.select((f) => f.language),
    );

    final tooltip = usePodcastIndex
        ? '${l10n.language}: ${language?.name ?? l10n.all}'
        : '${l10n.country}: ${country?.localize(l10n) ?? l10n.all}';

    return IconButton(
      tooltip: tooltip,
      icon: usePodcastIndex
          ? Icon(Iconz.globe)
          : country != null
          ? Center(
              child: Text(
                country.flag,
                textAlign: TextAlign.center,
                textHeightBehavior: const TextHeightBehavior(
                  applyHeightToFirstAscent: false,
                  applyHeightToLastDescent: false,
                ),
                style: const TextStyle(
                  fontSize: A.iconSize,
                  height: 1.0,
                  letterSpacing: 0,
                ),
              ),
            )
          : Icon(Iconz.globe),
      onPressed: () => AdaptiveModal.show(
        context: context,
        showConfirm: false,
        headerIcon: const SizedBox.shrink(),
        title: Text(usePodcastIndex ? l10n.language : l10n.country),
        content: const _PodcastChartsRegionPicker(),
      ),
    );
  }
}

class _PodcastChartsRegionPicker extends ConsumerWidget {
  const _PodcastChartsRegionPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usePodcastIndex =
        ref.watch(settingsBoolManagerProvider(SPKeys.usePodcastIndex)) ?? false;
    final country = ref.watch(
      podcastChartsFilterManagerProvider.select((f) => f.country),
    );
    final language = ref.watch(
      podcastChartsFilterManagerProvider.select((f) => f.language),
    );
    final favCountryCodes =
        ref.watch(settingsStringListManagerProvider(SPKeys.favCountryCodes)) ??
        const [];
    final favLanguageCodes =
        ref.watch(settingsStringListManagerProvider(SPKeys.favLanguageCodes)) ??
        const [];

    if (usePodcastIndex) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: A.smallSpacing),
        child: LanguageAutoComplete(
          value: language,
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
                .read(podcastChartsFilterManagerProvider.notifier)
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
      );
    }

    final sortedCountries = [
      ...Country.values.where((c) => favCountryCodes.contains(c.code)),
      ...Country.values.where((c) => !favCountryCodes.contains(c.code)),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: A.smallSpacing),
      child: CountryAutoComplete(
        value: country,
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
          ref.read(podcastChartsFilterManagerProvider.notifier).setCountry(v);
          ref
              .read(
                settingsStringManagerProvider(SPKeys.lastCountryCode).notifier,
              )
              .set(v?.code);
          Navigator.of(context).pop();
        },
      ),
    );
  }
}
