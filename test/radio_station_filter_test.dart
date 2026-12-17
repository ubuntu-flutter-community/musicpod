import 'package:flutter_test/flutter_test.dart';
import 'package:musicpod/common/data/audio.dart';
import 'package:musicpod/common/data/audio_type.dart';
import 'package:musicpod/radio/data/radio_station_filter.dart';

void main() {
  final stations = [
    const Audio(
      audioType: AudioType.radio,
      uuid: '1',
      title: 'Dark Symphony',
      bitRate: 192,
      codec: 'MP3',
      clicks: 92,
      language: 'english, german',
      radioTags: 'alternative,goth',
    ),
    const Audio(
      audioType: AudioType.radio,
      uuid: '2',
      title: 'BAGeL Radio',
      bitRate: 64,
      codec: 'AAC+',
      clicks: 249,
      language: 'english',
      radioTags: 'goth,darkwave',
    ),
    const Audio(
      audioType: AudioType.radio,
      uuid: '3',
      title: 'Aeternare',
      bitRate: 0,
      codec: 'UNKNOWN',
      clicks: 21,
      language: '',
      radioTags: 'darkwave,ebm',
    ),
  ];

  group('RadioStationFilter', () {
    test('sorts by clicks descending by default', () {
      const filter = RadioStationFilter();
      final result = filter.apply(stations);

      expect(result.map((s) => s.uuid), ['2', '1', '3']);
    });

    test('sorts by quality (bitRate descending, clicks tie-breaker)', () {
      const filter = RadioStationFilter(sort: RadioStationSort.quality);
      final result = filter.apply(stations);

      expect(result.map((s) => s.uuid), ['1', '2', '3']);
    });

    test('sorts by name case-insensitively', () {
      const filter = RadioStationFilter(sort: RadioStationSort.name);
      final result = filter.apply(stations);

      expect(result.map((s) => s.uuid), ['3', '2', '1']);
    });

    test('filters by codec, language, tag, and minBitRate', () {
      expect(
        const RadioStationFilter(
          codec: 'AAC+',
        ).apply(stations).map((s) => s.uuid),
        ['2'],
      );
      expect(
        const RadioStationFilter(
          language: 'german',
        ).apply(stations).map((s) => s.uuid),
        ['1'],
      );
      expect(
        const RadioStationFilter(
          tag: 'darkwave',
        ).apply(stations).map((s) => s.uuid),
        ['2', '3'],
      );
      expect(
        const RadioStationFilter(
          minBitRate: 128,
        ).apply(stations).map((s) => s.uuid),
        ['1'],
      );
    });

    test(
      'extracts available filter options ignoring UNKNOWN and empty values',
      () {
        expect(RadioStationFilter.availableCodecs(stations), ['AAC+', 'MP3']);
        expect(RadioStationFilter.availableLanguages(stations), [
          'english',
          'german',
        ]);
        expect(RadioStationFilter.availableBitRates(stations), [64, 128, 192]);
        expect(
          RadioStationFilter.availableTags(stations),
          containsAll(['goth', 'darkwave', 'alternative', 'ebm']),
        );
      },
    );
  });
}
