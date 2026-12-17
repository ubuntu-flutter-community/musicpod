import 'package:flutter/foundation.dart';
import 'package:podcast_search/podcast_search.dart';
import 'package:radio_browser_api/radio_browser_api.dart' hide Country;

import '../../common/view/languages.dart';
import '../../l10n/app_localizations.dart';

enum RadioDiscoverMode {
  country,
  language,
  tag;

  String localize(AppLocalizations l10n) => switch (this) {
    country => l10n.country,
    language => l10n.language,
    tag => l10n.tags,
  };
}

@immutable
class RadioDiscoverFilter {
  const RadioDiscoverFilter({
    this.mode = RadioDiscoverMode.country,
    this.country,
    this.language,
    this.tag,
    this.limit = defaultLimit,
  });

  static const int defaultLimit = 64;

  final RadioDiscoverMode mode;
  final Country? country;
  final SimpleLanguage? language;
  final Tag? tag;
  final int limit;

  RadioDiscoverFilter copyWith({
    RadioDiscoverMode? mode,
    ValueGetter<Country?>? country,
    ValueGetter<SimpleLanguage?>? language,
    ValueGetter<Tag?>? tag,
    int? limit,
  }) => RadioDiscoverFilter(
    mode: mode ?? this.mode,
    country: country != null ? country() : this.country,
    language: language != null ? language() : this.language,
    tag: tag != null ? tag() : this.tag,
    limit: limit ?? this.limit,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RadioDiscoverFilter &&
        other.mode == mode &&
        other.country == country &&
        other.language == language &&
        other.tag?.name == tag?.name &&
        other.limit == limit;
  }

  @override
  int get hashCode => Object.hash(mode, country, language, tag?.name, limit);
}
