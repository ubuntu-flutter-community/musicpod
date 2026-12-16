import 'package:flutter/foundation.dart';
import 'package:podcast_search/podcast_search.dart';

import '../../common/view/languages.dart';
import 'podcast_genre.dart';

@immutable
class PodcastChartsFilter {
  const PodcastChartsFilter({
    this.genre = PodcastGenre.all,
    this.country,
    this.language,
    this.limit = defaultLimit,
  });

  static const int defaultLimit = 32;

  final PodcastGenre genre;
  final Country? country;
  final SimpleLanguage? language;
  final int limit;

  PodcastChartsFilter copyWith({
    PodcastGenre? genre,
    ValueGetter<Country?>? country,
    ValueGetter<SimpleLanguage?>? language,
    int? limit,
  }) => PodcastChartsFilter(
    genre: genre ?? this.genre,
    country: country != null ? country() : this.country,
    language: language != null ? language() : this.language,
    limit: limit ?? this.limit,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PodcastChartsFilter &&
        other.genre == genre &&
        other.country == country &&
        other.language == language &&
        other.limit == limit;
  }

  @override
  int get hashCode => Object.hash(genre, country, language, limit);
}
