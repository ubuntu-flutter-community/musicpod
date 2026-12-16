import 'dart:async';

import 'package:collection/collection.dart';
import 'package:podcast_search/podcast_search.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/view/languages.dart';
import '../../dependencies.dart';
import '../../extensions/platform_x.dart';
import '../../extensions/ref_x.dart';
import '../../search/data/search_timeout_exception.dart';
import '../../settings/data/shared_preferences_keys.dart';
import '../../settings/service/settings_service.dart';
import '../data/podcast_charts_filter.dart';
import '../data/podcast_genre.dart';
import '../service/podcast_service.dart';

part 'podcast_charts_manager.g.dart';

@Riverpod(keepAlive: true)
class PodcastChartsFilterManager extends _$PodcastChartsFilterManager {
  SettingsService get _settingsService => di<SettingsService>();

  @override
  PodcastChartsFilter build() {
    final country = Country.values.firstWhereOrNull(
      (c) =>
          c.code ==
          (_settingsService.getString(SPKeys.lastCountryCode) ??
              systemCountryCode),
    );
    final language = Languages.defaultLanguages.firstWhereOrNull(
      (l) => l.isoCode == _settingsService.getString(SPKeys.lastLanguageCode),
    );
    return PodcastChartsFilter(country: country, language: language);
  }

  void setGenre(PodcastGenre genre) {
    if (genre == state.genre) return;
    state = state.copyWith(
      genre: genre,
      limit: PodcastChartsFilter.defaultLimit,
    );
  }

  void setCountry(Country? country) {
    if (country == state.country) return;
    state = state.copyWith(
      country: () => country,
      limit: PodcastChartsFilter.defaultLimit,
    );
  }

  void setLanguage(SimpleLanguage? language) {
    if (language == state.language) return;
    state = state.copyWith(
      language: () => language,
      limit: PodcastChartsFilter.defaultLimit,
    );
  }

  void incrementLimit([int step = 16]) {
    final next = (state.limit + step).clamp(
      PodcastChartsFilter.defaultLimit,
      PodcastService.podcastMaxLimit,
    );
    if (next == state.limit) return;
    state = state.copyWith(limit: next);
  }
}

@riverpod
class PodcastChartsManager extends _$PodcastChartsManager {
  PodcastService get _podcastService => di<PodcastService>();

  @override
  Future<SearchResult?> build({PodcastGenre? genre, int? limit}) async {
    ref.cacheFor(const Duration(minutes: 5));
    final filter = ref.watch(podcastChartsFilterManagerProvider);
    final effectiveGenre = genre ?? filter.genre;
    final effectiveLimit = limit ?? filter.limit;

    return _podcastService
        .search(
          searchQuery: null,
          podcastGenre: effectiveGenre,
          country: filter.country,
          language: filter.language,
          limit: effectiveLimit,
        )
        .timeout(
          const Duration(seconds: SearchTimeoutException.searchTimeoutSeconds),
          onTimeout: () => throw SearchTimeoutException(),
        );
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
