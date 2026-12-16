import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:musicpod/common/data/audio.dart';
import 'package:musicpod/common/data/audio_type.dart';
import 'package:musicpod/podcasts/data/podcast_genre.dart';
import 'package:musicpod/podcasts/manager/podcast_charts_manager.dart';
import 'package:musicpod/podcasts/service/podcast_service.dart';
import 'package:musicpod/radio/data/radio_discover_filter.dart';
import 'package:musicpod/radio/manager/radio_discover_manager.dart';
import 'package:musicpod/radio/manager/radio_tag_stations_manager.dart';
import 'package:musicpod/radio/service/radio_service.dart';
import 'package:musicpod/settings/service/settings_service.dart';
import 'package:podcast_search/podcast_search.dart';

import 'discover_managers_test.mocks.dart';

@GenerateMocks([PodcastService, RadioService, SettingsService])
void main() {
  late MockPodcastService mockPodcastService;
  late MockRadioService mockRadioService;
  late MockSettingsService mockSettingsService;
  late ProviderContainer container;

  setUp(() async {
    await GetIt.I.reset();
    mockPodcastService = MockPodcastService();
    mockRadioService = MockRadioService();
    mockSettingsService = MockSettingsService();

    when(mockSettingsService.getString(any)).thenReturn(null);
    when(
      mockRadioService.connectToServer(),
    ).thenAnswer((_) async => 'de1.api.radio-browser.info');

    GetIt.I.registerSingleton<PodcastService>(mockPodcastService);
    GetIt.I.registerSingleton<RadioService>(mockRadioService);
    GetIt.I.registerSingleton<SettingsService>(mockSettingsService);

    container = ProviderContainer();
  });

  tearDown(() async {
    container.dispose();
    await GetIt.I.reset();
  });

  group('PodcastChartsManager', () {
    test('loads charts for selected genre and increments limit', () async {
      when(
        mockPodcastService.search(
          searchQuery: anyNamed('searchQuery'),
          podcastGenre: anyNamed('podcastGenre'),
          country: anyNamed('country'),
          language: anyNamed('language'),
          limit: anyNamed('limit'),
          attribute: anyNamed('attribute'),
        ),
      ).thenAnswer((_) async => SearchResult(items: const []));

      container
          .read(podcastChartsFilterManagerProvider.notifier)
          .setGenre(PodcastGenre.technology);
      final result = await container.read(
        podcastChartsManagerProvider().future,
      );
      expect(result, isNotNull);

      verify(
        mockPodcastService.search(
          searchQuery: null,
          podcastGenre: PodcastGenre.technology,
          country: anyNamed('country'),
          language: anyNamed('language'),
          limit: 32,
          attribute: Attribute.none,
        ),
      ).called(1);

      container
          .read(podcastChartsFilterManagerProvider.notifier)
          .incrementLimit();
      expect(container.read(podcastChartsFilterManagerProvider).limit, 48);
    });
  });

  group('RadioDiscoverManager', () {
    test('searches stations by country when country is set', () async {
      const station = Audio(
        uuid: 'station-1',
        title: 'Berlin FM',
        audioType: AudioType.radio,
      );
      when(
        mockRadioService.search(
          country: anyNamed('country'),
          name: anyNamed('name'),
          state: anyNamed('state'),
          tag: anyNamed('tag'),
          language: anyNamed('language'),
          limit: anyNamed('limit'),
        ),
      ).thenAnswer((_) async => const [station]);

      container
          .read(radioDiscoverFilterManagerProvider.notifier)
          .setCountry(Country.germany);

      final stations = await container.read(
        radioDiscoverManagerProvider.future,
      );
      expect(stations, [station]);
      expect(
        container.read(radioDiscoverFilterManagerProvider).mode,
        RadioDiscoverMode.country,
      );

      verify(
        mockRadioService.search(
          country: 'Germany',
          limit: RadioDiscoverFilter.defaultLimit,
        ),
      ).called(1);
    });
  });

  group('RadioTagStationsManager', () {
    test('loads stations for a radio tag', () async {
      const station = Audio(
        uuid: 'station-2',
        title: 'Rock FM',
        audioType: AudioType.radio,
      );
      when(
        mockRadioService.search(
          country: anyNamed('country'),
          name: anyNamed('name'),
          state: anyNamed('state'),
          tag: anyNamed('tag'),
          language: anyNamed('language'),
          limit: anyNamed('limit'),
        ),
      ).thenAnswer((_) async => const [station]);

      final stations = await container.read(
        radioTagStationsManagerProvider('Rock').future,
      );
      expect(stations, [station]);

      verify(
        mockRadioService.search(
          tag: 'rock',
          limit: RadioTagStationsManager.defaultLimit,
        ),
      ).called(1);
    });
  });
}
