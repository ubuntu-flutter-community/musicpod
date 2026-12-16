import 'dart:async';

import 'package:collection/collection.dart';
import 'package:podcast_search/podcast_search.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/view/languages.dart';
import '../../dependencies.dart';
import '../../extensions/platform_x.dart';
import '../../extensions/ref_x.dart';
import '../../podcasts/service/podcast_service.dart';
import '../../settings/data/shared_preferences_keys.dart';
import '../../settings/service/settings_service.dart';

part 'podcast_quick_search_manager.g.dart';

@riverpod
class PodcastQuickSearchManager extends _$PodcastQuickSearchManager {
  @override
  Future<SearchResult?> build(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return null;

    var disposed = false;
    ref.onDispose(() => disposed = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (disposed) return null;

    ref.cacheFor(const Duration(minutes: 2));
    final settingsService = di<SettingsService>();
    final country = Country.values.firstWhereOrNull(
      (c) =>
          c.code ==
          (settingsService.getString(SPKeys.lastCountryCode) ??
              systemCountryCode),
    );
    final language = Languages.defaultLanguages.firstWhereOrNull(
      (l) => l.isoCode == settingsService.getString(SPKeys.lastLanguageCode),
    );

    return di<PodcastService>().search(
      searchQuery: trimmed,
      country: country,
      language: language,
      limit: 8,
    );
  }
}
