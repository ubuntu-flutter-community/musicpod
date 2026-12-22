import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:musicpod/dependencies.dart';
import 'package:musicpod/expose/service/expose_service.dart';
import 'package:musicpod/player/data/icy_meta_data.dart';
import 'package:musicpod/player/data/player_change.dart';
import 'package:musicpod/player/manager/blocked_icy_titles_manager.dart';
import 'package:musicpod/player/manager/icy_metadata_history_manager.dart';
import 'package:musicpod/player/manager/icy_metadata_manager.dart';
import 'package:musicpod/player/service/player_service.dart';
import 'package:musicpod/radio/service/online_art_service.dart';
import 'package:musicpod/settings/data/shared_preferences_keys.dart';
import 'package:musicpod/settings/service/settings_service.dart';

import 'icy_metadata_manager_test.mocks.dart';

IcyMetaData createMeta({
  String icyTitle = '',
  String icyName = '',
  String icyDescription = '',
}) => IcyMetaData(
  icyBr: '128',
  icyGenre: 'Pop',
  icyName: icyName,
  icyUrl: '',
  icyAudioInfo: '',
  icyPub: '',
  icyDescription: icyDescription,
  icyTitle: icyTitle,
);

@GenerateMocks([
  PlayerService,
  ExposeService,
  OnlineArtService,
  SettingsService,
])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late MockPlayerService mockPlayerService;
  late MockExposeService mockExposeService;
  late MockOnlineArtService mockOnlineArtService;
  late MockSettingsService mockSettingsService;

  late StreamController<PlayerChange> changesController;

  setUp(() async {
    await GetIt.I.reset();
    mockPlayerService = MockPlayerService();
    mockExposeService = MockExposeService();
    mockOnlineArtService = MockOnlineArtService();
    mockSettingsService = MockSettingsService();

    changesController = StreamController<PlayerChange>.broadcast();

    when(mockPlayerService.changes).thenAnswer((_) => changesController.stream);
    when(mockPlayerService.icyMetaData).thenReturn(null);
    when(mockPlayerService.icyMetaDataHistory).thenReturn(const {});

    when(mockSettingsService.changes).thenAnswer((_) => const Stream.empty());
    when(
      mockSettingsService.getStringList(SPKeys.blockedIcyTitles),
    ).thenReturn(null);
    when(mockSettingsService.setValue(any, any)).thenAnswer((_) async => true);
    when(mockSettingsService.getBool(SPKeys.dataSafeMode)).thenReturn(false);

    di.registerSingleton<SettingsService>(mockSettingsService);
    di.registerSingleton<PlayerService>(mockPlayerService);
    di.registerSingleton<ExposeService>(mockExposeService);
    di.registerSingleton<OnlineArtService>(mockOnlineArtService);

    container = ProviderContainer();
  });

  tearDown(() {
    changesController.close();
    container.dispose();
  });

  group('BlockedIcyTitlesManager', () {
    test('initializes with default blocked titles when settings is null', () {
      final blocked = container.read(blockedIcyTitlesManagerProvider);
      expect(blocked, contains('Advertisement'));
      expect(blocked, contains('Werbung'));
    });

    test('add and remove persist updated list to SettingsService', () async {
      final notifier = container.read(blockedIcyTitlesManagerProvider.notifier);

      await notifier.add('My Sponsor');
      expect(
        container.read(blockedIcyTitlesManagerProvider),
        contains('My Sponsor'),
      );
      verify(
        mockSettingsService.setValue(
          SPKeys.blockedIcyTitles,
          argThat(contains('My Sponsor')),
        ),
      ).called(1);

      await notifier.remove('My Sponsor');
      expect(
        container.read(blockedIcyTitlesManagerProvider),
        isNot(contains('My Sponsor')),
      );
    });
  });

  group('IcyMetadataHistoryManager', () {
    test('add, remove, filteredHistory, and MetadataChange updates', () async {
      final notifier = container.read(
        icyMetadataHistoryManagerProvider.notifier,
      );
      expect(container.read(icyMetadataHistoryManagerProvider), isEmpty);

      final m1 = createMeta(icyTitle: 'Artist A - Song 1', icyName: 'Rock FM');
      final m2 = createMeta(icyTitle: 'Artist B - Song 2', icyName: 'Jazz FM');

      notifier.add(icyTitle: m1.icyTitle, icyMetaData: m1);
      changesController.add(MetadataChange(m2));
      await pumpEventQueue();

      final state = container.read(icyMetadataHistoryManagerProvider);
      expect(state.length, 2);
      expect(notifier.getMetadata('Artist A - Song 1'), m1);
      expect(notifier.getMetadata('Artist B - Song 2'), m2);

      final filtered = notifier.filteredHistory(filter: 'Rock').toList();
      expect(filtered.length, 1);
      expect(filtered.first.key, 'Artist A - Song 1');

      notifier.remove('Artist A - Song 1');
      expect(container.read(icyMetadataHistoryManagerProvider).length, 1);
      verify(
        mockPlayerService.removeIcyMetaDataHistory('Artist A - Song 1'),
      ).called(1);
    });
  });

  group('IcyMetadataManager', () {
    test(
      'updates on MetadataChange and resets on MetadataChange(null)',
      () async {
        expect(container.read(icyMetadataManagerProvider), isNull);

        final meta = createMeta(
          icyTitle: 'Queen - Radio Ga Ga',
          icyName: 'Rock FM',
        );
        changesController.add(MetadataChange(meta));
        await pumpEventQueue();
        expect(container.read(icyMetadataManagerProvider), meta);

        changesController.add(const MetadataChange(null));
        await pumpEventQueue();
        expect(container.read(icyMetadataManagerProvider), isNull);
      },
    );
  });
}
