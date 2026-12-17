import '../../common/data/audio.dart';

enum RadioStationSort { clicks, quality, name }

class RadioStationFilter {
  const RadioStationFilter({
    this.sort = RadioStationSort.clicks,
    this.codec,
    this.language,
    this.tag,
    this.minBitRate,
  });

  final RadioStationSort sort;
  final String? codec;
  final String? language;
  final String? tag;
  final int? minBitRate;

  bool get isActive =>
      codec != null || language != null || tag != null || minBitRate != null;

  RadioStationFilter copyWith({
    RadioStationSort? sort,
    String? codec,
    bool clearCodec = false,
    String? language,
    bool clearLanguage = false,
    String? tag,
    bool clearTag = false,
    int? minBitRate,
    bool clearMinBitRate = false,
  }) => RadioStationFilter(
    sort: sort ?? this.sort,
    codec: clearCodec ? null : (codec ?? this.codec),
    language: clearLanguage ? null : (language ?? this.language),
    tag: clearTag ? null : (tag ?? this.tag),
    minBitRate: clearMinBitRate ? null : (minBitRate ?? this.minBitRate),
  );

  List<Audio> apply(List<Audio> stations) {
    final filtered = stations.where((station) {
      if (codec != null) {
        final stationCodec = _normalizedCodec(station.codec);
        if (stationCodec != codec) return false;
      }
      if (language != null) {
        final langs = _extractLanguages(station.language);
        if (!langs.contains(language)) return false;
      }
      if (tag != null) {
        final tags = _extractTags(station.tags);
        if (!tags.contains(tag)) return false;
      }
      if (minBitRate != null) {
        if ((station.bitRate ?? 0) < minBitRate!) return false;
      }
      return true;
    }).toList();

    switch (sort) {
      case RadioStationSort.clicks:
        filtered.sort((a, b) => (b.clicks ?? 0).compareTo(a.clicks ?? 0));
      case RadioStationSort.quality:
        filtered.sort((a, b) {
          final byBitRate = (b.bitRate ?? 0).compareTo(a.bitRate ?? 0);
          if (byBitRate != 0) return byBitRate;
          return (b.clicks ?? 0).compareTo(a.clicks ?? 0);
        });
      case RadioStationSort.name:
        filtered.sort(
          (a, b) => (a.title ?? '').toLowerCase().compareTo(
            (b.title ?? '').toLowerCase(),
          ),
        );
    }

    return filtered;
  }

  static const List<int> _bitRateThresholds = [64, 128, 192, 256, 320];

  static List<int> availableBitRates(List<Audio> stations) {
    final maxBitRate = stations.fold<int>(
      0,
      (max, s) => (s.bitRate ?? 0) > max ? s.bitRate! : max,
    );
    return _bitRateThresholds.where((t) => t <= maxBitRate).toList();
  }

  static List<String> availableCodecs(List<Audio> stations) {
    final codecs = <String>{};
    for (final s in stations) {
      final c = _normalizedCodec(s.codec);
      if (c != null) codecs.add(c);
    }
    return codecs.toList()..sort();
  }

  static List<String> availableLanguages(List<Audio> stations) {
    final languages = <String>{};
    for (final s in stations) {
      languages.addAll(_extractLanguages(s.language));
    }
    return languages.toList()..sort();
  }

  static List<String> availableTags(List<Audio> stations, {int limit = 20}) {
    final counts = <String, int>{};
    for (final s in stations) {
      for (final t in _extractTags(s.tags)) {
        counts[t] = (counts[t] ?? 0) + 1;
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    return sorted.take(limit).map((e) => e.key).toList();
  }

  static String? _normalizedCodec(String? raw) {
    final trimmed = raw?.trim().toUpperCase();
    if (trimmed == null || trimmed.isEmpty || trimmed == 'UNKNOWN') {
      return null;
    }
    return trimmed;
  }

  static Iterable<String> _extractLanguages(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    return raw
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty);
  }

  static Iterable<String> _extractTags(List<String>? raw) {
    if (raw == null || raw.isEmpty) return const [];
    return raw.map((e) => e.trim().toLowerCase()).where((e) => e.isNotEmpty);
  }
}
