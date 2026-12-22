import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:musicpod/cast/service/cast_service.dart';
import 'package:musicpod/expose/service/expose_service.dart';
import 'package:musicpod/local_audio/service/local_cover_service.dart';
import 'package:musicpod/player/data/icy_meta_data.dart';
import 'package:musicpod/player/data/player_change.dart';
import 'package:musicpod/player/persistence/player_dao.dart';
import 'package:musicpod/player/service/media_kit_service.dart';
import 'package:musicpod/player/service/player_service.dart';
import 'package:musicpod/podcasts/service/podcast_service.dart';
import 'package:musicpod/radio/service/online_art_service.dart';
import 'package:musicpod/settings/data/shared_preferences_keys.dart';
import 'package:musicpod/settings/service/settings_service.dart';

import 'player_service_metadata_test.mocks.dart';

IcyMetaData _createMeta({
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
  MediaKitService,
  CastService,
  LocalCoverService,
  PodcastService,
  PlayerDao,
  ExposeService,
  OnlineArtService,
  SettingsService,
])
void main() {
  late PlayerService playerService;
  late MockMediaKitService mockMediaKitService;
  late MockCastService mockCastService;
  late MockLocalCoverService mockLocalCoverService;
  late MockPodcastService mockPodcastService;
  late MockPlayerDao mockPlayerDao;
  late MockExposeService mockExposeService;
  late MockOnlineArtService mockOnlineArtService;
  late MockSettingsService mockSettingsService;

  setUp(() {
    mockMediaKitService = MockMediaKitService();
    mockCastService = MockCastService();
    mockLocalCoverService = MockLocalCoverService();
    mockPodcastService = MockPodcastService();
    mockPlayerDao = MockPlayerDao();
    mockExposeService = MockExposeService();
    mockOnlineArtService = MockOnlineArtService();
    mockSettingsService = MockSettingsService();

    when(
      mockSettingsService.getStringList(SPKeys.blockedIcyTitles),
    ).thenReturn(null);
    when(mockSettingsService.getBool(SPKeys.dataSafeMode)).thenReturn(false);
    when(
      mockLocalCoverService.createMediaControlsArtUri(audio: anyNamed('audio')),
    ).thenAnswer((_) async => null);
    when(
      mockExposeService.exposeTitleOnline(
        title: anyNamed('title'),
        artist: anyNamed('artist'),
        additionalInfo: anyNamed('additionalInfo'),
        imageUrl: anyNamed('imageUrl'),
      ),
    ).thenAnswer((_) async {});

    playerService = PlayerService(
      mediaKitService: mockMediaKitService,
      castService: mockCastService,
      exposeService: mockExposeService,
      localCoverService: mockLocalCoverService,
      podcastService: mockPodcastService,
      dao: mockPlayerDao,
      settingsService: mockSettingsService,
      onlineArtService: mockOnlineArtService,
    );
  });

  group('PlayerService ICY metadata processing', () {
    test(
      'IcyMetaData.isValid filters empty, blocked, and description matches',
      () {
        const blocked = ['Advertisement'];

        expect(
          _createMeta(icyTitle: '').isValid(blockedTitles: blocked),
          isFalse,
        );
        expect(
          _createMeta(
            icyTitle: 'This is an Advertisement break',
          ).isValid(blockedTitles: blocked),
          isFalse,
        );
        expect(
          _createMeta(
            icyTitle: 'Best Rock Station Live',
            icyDescription: 'Best Rock Station',
          ).isValid(blockedTitles: blocked),
          isFalse,
        );
        expect(
          _createMeta(
            icyTitle: 'Queen - Bohemian Rhapsody',
            icyDescription: 'Best Rock Station',
          ).isValid(blockedTitles: blocked),
          isTrue,
        );
      },
    );

    test(
      'digestIcyMetaData updates metadata, history, and emits MetadataChange',
      () async {
        when(
          mockOnlineArtService.fetchAlbumArt(icyTitle: anyNamed('icyTitle')),
        ).thenAnswer((_) async => null);

        final emitted = <MetadataChange>[];
        final sub = playerService.changes.whereType<MetadataChange>().listen(
          emitted.add,
        );
        addTearDown(sub.cancel);

        final meta = _createMeta(
          icyTitle: 'Pink Floyd - Time',
          icyName: 'Classic Rock',
        );
        await playerService.digestIcyMetaData(meta);

        expect(playerService.icyMetaData?.icyTitle, 'Pink Floyd - Time');
        expect(
          playerService.icyMetaDataHistory.containsKey('Pink Floyd - Time'),
          isTrue,
        );
        expect(emitted.length, 1);
        expect(emitted.first.metadata?.icyTitle, 'Pink Floyd - Time');
      },
    );

    test('honors dataSafeMode by skipping fetchAlbumArt', () async {
      when(mockSettingsService.getBool(SPKeys.dataSafeMode)).thenReturn(true);

      await playerService.digestIcyMetaData(
        _createMeta(icyTitle: 'Daft Punk - One More Time', icyName: 'Electro'),
      );

      verifyNever(
        mockOnlineArtService.fetchAlbumArt(icyTitle: anyNamed('icyTitle')),
      );
    });
  });
}
