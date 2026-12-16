import 'package:flutter/foundation.dart';
import 'package:podcast_search/podcast_search.dart';

import '../../common/view/languages.dart';
import '../../l10n/app_localizations.dart';

enum RadioDiscoverMode {
  country,
  language;

  String localize(AppLocalizations l10n) => switch (this) {
    country => l10n.country,
    language => l10n.language,
  };
}

@immutable
class RadioDiscoverFilter {
  const RadioDiscoverFilter({
    this.mode = RadioDiscoverMode.country,
    this.country,
    this.language,
    this.limit = defaultLimit,
  });

  static const int defaultLimit = 64;

  final RadioDiscoverMode mode;
  final Country? country;
  final SimpleLanguage? language;
  final int limit;

  RadioDiscoverFilter copyWith({
    RadioDiscoverMode? mode,
    ValueGetter<Country?>? country,
    ValueGetter<SimpleLanguage?>? language,
    int? limit,
  }) => RadioDiscoverFilter(
    mode: mode ?? this.mode,
    country: country != null ? country() : this.country,
    language: language != null ? language() : this.language,
    limit: limit ?? this.limit,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RadioDiscoverFilter &&
        other.mode == mode &&
        other.country == country &&
        other.language == language &&
        other.limit == limit;
  }

  @override
  int get hashCode => Object.hash(mode, country, language, limit);
}
