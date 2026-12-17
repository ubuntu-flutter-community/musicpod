import 'dart:async';

import 'package:collection/collection.dart';
import 'package:podcast_search/podcast_search.dart';
import 'package:radio_browser_api/radio_browser_api.dart' hide Country;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/data/audio.dart';
import '../../common/view/languages.dart';
import '../../dependencies.dart';
import '../../extensions/platform_x.dart';
import '../../extensions/ref_x.dart';
import '../../extensions/string_x.dart';
import '../../search/data/search_timeout_exception.dart';
import '../../settings/data/shared_preferences_keys.dart';
import '../../settings/service/settings_service.dart';
import '../data/radio_discover_filter.dart';
import '../service/radio_service.dart';
import 'radio_manager.dart';

part 'radio_discover_manager.g.dart';

@Riverpod(keepAlive: true)
class RadioDiscoverFilterManager extends _$RadioDiscoverFilterManager {
  SettingsService get _settingsService => di<SettingsService>();

  @override
  RadioDiscoverFilter build() {
    final country = Country.values.firstWhereOrNull(
      (c) =>
          c.code ==
          (_settingsService.getString(SPKeys.lastCountryCode) ??
              systemCountryCode),
    );
    final language = Languages.defaultLanguages.firstWhereOrNull(
      (l) => l.isoCode == _settingsService.getString(SPKeys.lastLanguageCode),
    );
    return RadioDiscoverFilter(country: country, language: language);
  }

  void setMode(RadioDiscoverMode mode) {
    if (mode == state.mode) return;
    state = state.copyWith(mode: mode, limit: RadioDiscoverFilter.defaultLimit);
  }

  void setCountry(Country? country) {
    state = state.copyWith(
      mode: RadioDiscoverMode.country,
      country: () => country,
      limit: RadioDiscoverFilter.defaultLimit,
    );
  }

  void setLanguage(SimpleLanguage? language) {
    state = state.copyWith(
      mode: RadioDiscoverMode.language,
      language: () => language,
      limit: RadioDiscoverFilter.defaultLimit,
    );
  }

  void setTag(Tag? tag) {
    state = state.copyWith(
      mode: RadioDiscoverMode.tag,
      tag: () => tag,
      limit: RadioDiscoverFilter.defaultLimit,
    );
  }

  void incrementLimit([int step = 32]) {
    state = state.copyWith(limit: state.limit + step);
  }
}

@riverpod
class RadioDiscoverManager extends _$RadioDiscoverManager {
  RadioService get _radioService => di<RadioService>();

  @override
  Future<List<Audio>> build() async {
    ref.cacheFor(const Duration(minutes: 5));
    final filter = ref.watch(radioDiscoverFilterManagerProvider);
    await ref.watch(radioManagerProvider.future);

    final Future<List<Audio>?> searchFuture = switch (filter.mode) {
      RadioDiscoverMode.country => _radioService.search(
        country: filter.country?.name.camelToSentence,
        limit: filter.limit,
      ),
      RadioDiscoverMode.language => _radioService.search(
        language: filter.language?.name.toLowerCase(),
        limit: filter.limit,
      ),
      RadioDiscoverMode.tag => _radioService.search(
        tag: filter.tag?.name,
        limit: filter.limit,
      ),
    };

    final stations = await searchFuture.timeout(
      const Duration(seconds: SearchTimeoutException.searchTimeoutSeconds),
      onTimeout: () => throw SearchTimeoutException(),
    );

    return (stations ?? const <Audio>[])
        .where((station) => station.uuid != null)
        .toList();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
