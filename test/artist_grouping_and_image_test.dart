import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:musicpod/common/data/audio.dart';
import 'package:musicpod/common/data/audio_type.dart';
import 'package:musicpod/common/persistence/database.dart';
import 'package:musicpod/common/view/four_images_grid.dart';
import 'package:musicpod/common/view/round_image_container.dart';
import 'package:musicpod/local_audio/persistence/local_audio_dao.dart';
import 'package:musicpod/local_audio/service/local_audio_service.dart';
import 'package:musicpod/local_audio/service/local_cover_service.dart';
import 'package:musicpod/local_audio/view/artist_image.dart';
import 'package:musicpod/local_audio/view/local_cover.dart';

import 'test_scope_helper.dart';

// 1x1 transparent PNG
final _validPngBytes = Uint8List.fromList([
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

void main() {
  group('LocalAudioDao case-insensitive artist grouping', () {
    late Database db;
    late LocalAudioDao dao;

    setUp(() {
      db = Database(NativeDatabase.memory());
      dao = LocalAudioDao(database: db);
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'persistAudios groups artists case-insensitively and preserves albums',
      () async {
        await dao.persistAudios([
          const Audio(
            path: '/music/midian/01.mp3',
            audioType: AudioType.local,
            title: 'Cthulhu Dawn',
            artist: 'Cradle Of Filth',
            albumArtist: 'Cradle Of Filth',
            album: 'Midian',
          ),
          const Audio(
            path: '/music/dusk/01.mp3',
            audioType: AudioType.local,
            title: 'Funeral in Carpathia',
            artist: 'Cradle of Filth',
            albumArtist: 'Cradle of Filth',
            album: 'Dusk and Her Embrace',
          ),
        ]);

        final artists = await dao.findAllArtists();
        expect(artists, hasLength(1));
        expect(artists!.single.toLowerCase(), 'cradle of filth');

        final albumIds = await dao.findAlbumIDsOfArtist('cradle of filth');
        expect(albumIds, hasLength(2));

        final tracks = await dao.loadTitlesOfArtist('CRADLE OF FILTH');
        expect(tracks, hasLength(2));
      },
    );

    test(
      'deduplicates pre-existing mixed-case artist rows on read and merges their albums and tracks',
      () async {
        // Simulate an existing DB that already contains duplicate casings.
        await db
            .into(db.artistTable)
            .insert(ArtistTableCompanion.insert(name: 'Cradle Of Filth'));
        await db
            .into(db.artistTable)
            .insert(ArtistTableCompanion.insert(name: 'Cradle of Filth'));

        final album1 = await db
            .into(db.albumTable)
            .insert(
              AlbumTableCompanion.insert(
                name: 'Midian',
                artist: 'Cradle Of Filth',
              ),
            );
        final album2 = await db
            .into(db.albumTable)
            .insert(
              AlbumTableCompanion.insert(
                name: 'Dusk',
                artist: 'Cradle of Filth',
              ),
            );

        await db
            .into(db.trackTable)
            .insert(
              TrackTableCompanion.insert(
                name: 'Track 1',
                path: '/a.mp3',
                album: Value(album1),
                artist: const Value('Cradle Of Filth'),
              ),
            );
        await db
            .into(db.trackTable)
            .insert(
              TrackTableCompanion.insert(
                name: 'Track 2',
                path: '/b.mp3',
                album: Value(album2),
                artist: const Value('Cradle of Filth'),
              ),
            );

        expect(await dao.findAllArtists(), hasLength(1));
        expect(await dao.loadAllArtists(), hasLength(1));
        expect((await dao.search('cradle'))!.artists, hasLength(1));
        expect(
          await dao.findAlbumIDsOfArtist('Cradle Of Filth'),
          unorderedEquals([album1, album2]),
        );
        expect(await dao.loadTitlesOfArtist('Cradle Of Filth'), hasLength(2));
      },
    );
  });

  group('ArtistImage single-cover circle fill', () {
    late MockLocalAudioService mockLocalAudioService;
    late MockLocalCoverService mockLocalCoverService;

    setUp(() {
      pushTestScope(mocks: [LocalAudioService, LocalCoverService]);
      mockLocalAudioService =
          testMock<LocalAudioService>() as MockLocalAudioService;
      mockLocalCoverService =
          testMock<LocalCoverService>() as MockLocalCoverService;
    });

    tearDown(() async {
      await popTestScope();
    });

    testWidgets(
      'fills the entire circle when only one of multiple albums has cover art',
      (tester) async {
        when(
          mockLocalAudioService.findAlbumIDsOfArtist('Cradle of Filth'),
        ).thenAnswer((_) async => [1, 2, 3, 4]);
        when(
          mockLocalCoverService.getCover(albumId: 1),
        ).thenAnswer((_) async => null);
        when(
          mockLocalCoverService.getCover(albumId: 2),
        ).thenAnswer((_) async => _validPngBytes);
        when(
          mockLocalCoverService.getCover(albumId: 3),
        ).thenAnswer((_) async => null);
        when(
          mockLocalCoverService.getCover(albumId: 4),
        ).thenAnswer((_) async => null);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: ArtistImage(artist: 'Cradle of Filth', dimension: 160),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final container = tester.widget<RoundImageContainer>(
          find.byType(RoundImageContainer),
        );
        expect(container.images, hasLength(1));
        expect(find.byType(LocalCover), findsOneWidget);
        expect(
          tester.widget<LocalCover>(find.byType(LocalCover)).dimension,
          160,
        );
        expect(find.byType(FourImagesGrid), findsNothing);
      },
    );

    testWidgets('uses diagonal split when two albums have cover art', (
      tester,
    ) async {
      when(
        mockLocalAudioService.findAlbumIDsOfArtist('Epica'),
      ).thenAnswer((_) async => [10, 20, 30]);
      when(
        mockLocalCoverService.getCover(albumId: 10),
      ).thenAnswer((_) async => _validPngBytes);
      when(
        mockLocalCoverService.getCover(albumId: 20),
      ).thenAnswer((_) async => null);
      when(
        mockLocalCoverService.getCover(albumId: 30),
      ).thenAnswer((_) async => _validPngBytes);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(body: ArtistImage(artist: 'Epica', dimension: 160)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final container = tester.widget<RoundImageContainer>(
        find.byType(RoundImageContainer),
      );
      expect(container.images, hasLength(2));
      expect(find.byType(LocalCover), findsNWidgets(2));
      expect(find.byType(FourImagesGrid), findsNothing);
    });
  });
}
