import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:musicpod/common/persistence/database.dart';
import 'package:musicpod/local_audio/manager/local_audio_manager.dart';
import 'package:musicpod/local_audio/manager/pinned_album_ids_manager.dart';
import 'package:musicpod/local_audio/service/local_audio_service.dart';
import 'package:musicpod/player/service/player_service.dart';
import 'package:musicpod/podcasts/manager/subscribed_podcasts_manager.dart';
import 'package:musicpod/podcasts/service/podcast_service.dart';
import 'package:musicpod/radio/manager/radio_fav_tag_manager.dart';
import 'package:musicpod/radio/manager/radio_star_station_manager.dart';
import 'package:musicpod/radio/service/radio_service.dart';
import 'package:musicpod/settings/data/settings_change.dart';
import 'package:musicpod/settings/service/settings_service.dart';
import 'package:musicpod/settings/manager/settings_manager.dart';
import 'package:musicpod/settings/manager/wipe_manager.dart';

import 'mpv_metadata_manager_test.mocks.dart';
import 'wipe_manager_test.mocks.dart' hide MockSettingsService;

@GenerateMocks([
  PodcastService,
  RadioService,
  LocalAudioService,
  Database,
  SettingsService,
])
void main() {
  late MockPodcastService mockPodcastService;
  late MockRadioService mockRadioService;
  late MockLocalAudioService mockLocalAudioService;
  late MockDatabase mockDatabase;
  late MockPlayerService mockPlayerService;
  late MockSettingsService mockSettingsService;

  setUp(() async {
    await GetIt.I.reset();

    mockPodcastService = MockPodcastService();
    mockRadioService = MockRadioService();
    mockLocalAudioService = MockLocalAudioService();
    mockDatabase = MockDatabase();
    mockPlayerService = MockPlayerService();
    mockSettingsService = MockSettingsService();

    // Default stubbing
    when(
      mockPodcastService.wipeAndBuildPodcastLibrary(),
    ).thenAnswer((_) async {});
    when(mockRadioService.wipeRadioLibrary()).thenAnswer((_) async {});
    when(
      mockLocalAudioService.init(
        newDirectory: anyNamed('newDirectory'),
        forceInit: anyNamed('forceInit'),
        updateProgress: anyNamed('updateProgress'),
      ),
    ).thenAnswer((_) async => (failedImports: <String>[]));
    when(
      mockLocalAudioService.findPinnedAlbumIDs(),
    ).thenAnswer((_) async => const <int>[]);
    when(mockDatabase.reclaimDiskSpace()).thenAnswer((_) async {});
    when(mockPlayerService.changes).thenAnswer((_) => const Stream.empty());
    when(mockPlayerService.lastPositions).thenReturn({});
    when(mockPlayerService.clearAllLastPositions()).thenAnswer((_) async {});
    when(mockPlayerService.resetPlayerState()).thenAnswer((_) async {});

    when(mockSettingsService.changes).thenAnswer((_) => const Stream.empty());
    when(mockSettingsService.wipeAllSettings()).thenAnswer((_) async => true);

    GetIt.I.registerSingleton<PodcastService>(mockPodcastService);
    GetIt.I.registerSingleton<RadioService>(mockRadioService);
    GetIt.I.registerSingleton<LocalAudioService>(mockLocalAudioService);
    GetIt.I.registerSingleton<Database>(mockDatabase);
    GetIt.I.registerSingleton<PlayerService>(mockPlayerService);
    GetIt.I.registerSingleton<SettingsService>(mockSettingsService);
  });

  tearDown(() async {
    await GetIt.I.reset();
  });

  test(
    'wipe({WipeType.localAudio}) initializes localAudioService with empty directory and invalidates providers',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      var localAudioInvalidated = false;
      var pinnedAlbumsInvalidated = false;

      container.listen(localAudioManagerProvider, (_, __) {
        localAudioInvalidated = true;
      });
      container.listen(pinnedAlbumIDsManagerProvider, (_, __) {
        pinnedAlbumsInvalidated = true;
      });

      await container.read(wipeManagerProvider.notifier).wipe({
        WipeType.localAudio,
      });
      await pumpEventQueue();

      verify(
        mockLocalAudioService.init(newDirectory: '', forceInit: true),
      ).called(1);

      verify(mockDatabase.reclaimDiskSpace()).called(1);
      expect(localAudioInvalidated, isTrue);
      expect(pinnedAlbumsInvalidated, isTrue);
    },
  );

  test(
    'wipe({WipeType.radio}) wipes radio library and invalidates star station and fav tag providers',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      var starStationInvalidated = false;
      var favTagInvalidated = false;

      when(
        mockRadioService.getStarredStations(),
      ).thenAnswer((_) async => <String>{});
      when(
        mockRadioService.getFavRadioTags(),
      ).thenAnswer((_) async => <String>{});

      await container.read(radioStarStationManagerProvider.future);
      await container.read(radioFavTagManagerProvider.future);

      container.listen(radioStarStationManagerProvider, (_, __) {
        starStationInvalidated = true;
      });
      container.listen(radioFavTagManagerProvider, (_, __) {
        favTagInvalidated = true;
      });

      await container.read(wipeManagerProvider.notifier).wipe({WipeType.radio});
      await pumpEventQueue();

      verify(mockRadioService.wipeRadioLibrary()).called(1);
      verify(mockDatabase.reclaimDiskSpace()).called(1);
      expect(starStationInvalidated, isTrue);
      expect(favTagInvalidated, isTrue);
    },
  );

  test(
    'wipe({WipeType.podcasts}) wipes podcast library, clears positions, and invalidates subscribed podcasts provider',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      var subscribedInvalidated = false;
      container.listen(subscribedPodcastsManagerProvider, (_, __) {
        subscribedInvalidated = true;
      });

      when(
        mockPodcastService.getSubscribedPodcasts(),
      ).thenAnswer((_) async => {});

      await container.read(wipeManagerProvider.notifier).wipe({
        WipeType.podcasts,
      });
      await pumpEventQueue();

      verify(mockPodcastService.wipeAndBuildPodcastLibrary()).called(1);
      verify(mockPlayerService.clearAllLastPositions()).called(1);
      verify(mockDatabase.reclaimDiskSpace()).called(1);
      expect(subscribedInvalidated, isTrue);
    },
  );

  test(
    'wipe({WipeType.settings}) wipes settings and resets settings providers',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final settingsChanges = StreamController<SettingsChange>.broadcast(
        sync: true,
      );
      addTearDown(settingsChanges.close);

      when(
        mockSettingsService.changes,
      ).thenAnswer((_) => settingsChanges.stream);
      when(mockSettingsService.getBool('test_bool')).thenReturn(true);
      when(mockSettingsService.getInt('test_int')).thenReturn(42);
      when(mockSettingsService.wipeAllSettings()).thenAnswer((_) async {
        settingsChanges.add(const SettingsClearChange());
      });

      container.read(settingsScrollIndexProvider.notifier).set(5);

      container.read(settingsBoolManagerProvider('test_bool'));
      container.read(settingsIntManagerProvider('test_int'));
      container.read(settingsScrollIndexProvider);

      var boolReset = false;
      var intReset = false;
      var scrollInvalidated = false;

      container.listen(settingsBoolManagerProvider('test_bool'), (_, next) {
        if (next == null) boolReset = true;
      });
      container.listen(settingsIntManagerProvider('test_int'), (_, next) {
        if (next == null) intReset = true;
      });
      container.listen(settingsScrollIndexProvider, (_, __) {
        scrollInvalidated = true;
      });

      await container.read(wipeManagerProvider.notifier).wipe({
        WipeType.settings,
      });
      await pumpEventQueue();

      verify(mockSettingsService.wipeAllSettings()).called(1);
      expect(boolReset, isTrue);
      expect(intReset, isTrue);
      expect(scrollInvalidated, isTrue);
    },
  );

  test(
    'wipe() with no arguments wipes all types and reclaims disk space',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container.read(wipeManagerProvider.notifier).wipe();

      verify(mockPodcastService.wipeAndBuildPodcastLibrary()).called(1);
      verify(mockRadioService.wipeRadioLibrary()).called(1);
      verify(
        mockLocalAudioService.init(newDirectory: '', forceInit: true),
      ).called(1);
      verify(mockPlayerService.resetPlayerState()).called(1);
      verify(
        mockSettingsService.wipeAllSettings(),
      ).called(greaterThanOrEqualTo(1));
      verify(mockDatabase.reclaimDiskSpace()).called(1);
    },
  );
}
