import 'dart:io' as io;
import 'dart:typed_data';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart' hide isWindows;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:musicpod/common/data/audio.dart';
import 'package:musicpod/common/data/audio_type.dart';
import 'package:musicpod/common/util/failed_image_urls.dart';
import 'package:musicpod/extensions/platform_x.dart';
import 'package:musicpod/local_audio/persistence/local_audio_dao.dart';
import 'package:musicpod/local_audio/service/local_cover_service.dart';

import 'local_cover_service_test.mocks.dart';

@GenerateMocks([LocalAudioDao, BaseCacheManager])
void main() {
  late MockLocalAudioDao mockDao;
  late MockBaseCacheManager mockCacheManager;
  late LocalCoverService service;

  setUp(() {
    FailedImageUrls.clear();
    mockDao = MockLocalAudioDao();
    mockCacheManager = MockBaseCacheManager();
    service = LocalCoverService(dao: mockDao, cacheManager: mockCacheManager);
  });

  group('LocalCoverService.createMediaControlsArtUri', () {
    test(
      'returns file URI when remote artwork is downloaded via cache manager',
      () async {
        const url = 'https://example.com/cover.jpg';
        final cachedFile = MemoryFileSystem().file('/cache/cover.jpg');
        when(
          mockCacheManager.getFileStream(url, withProgress: false),
        ).thenAnswer(
          (_) => Stream.value(
            FileInfo(
              cachedFile,
              FileSource.Online,
              DateTime.now().add(const Duration(days: 1)),
              url,
            ),
          ),
        );

        final uri = await service.createMediaControlsArtUri(
          audio: const Audio(audioType: AudioType.radio, imageUrl: url),
        );

        expect(uri, Uri.file(cachedFile.path, windows: isWindows));
        verify(
          mockCacheManager.getFileStream(url, withProgress: false),
        ).called(1);
      },
    );

    test(
      'returns null and records failure on 404 HttpExceptionWithStatus',
      () async {
        const url = 'https://assets.laut.fm/missing?t=_120x120';
        when(
          mockCacheManager.getFileStream(url, withProgress: false),
        ).thenAnswer(
          (_) => Stream.error(
            HttpExceptionWithStatus(404, 'Not Found', uri: Uri.parse(url)),
          ),
        );

        for (var i = 0; i <= FailedImageUrls.maxFailures; i++) {
          final uri = await service.createMediaControlsArtUri(
            audio: const Audio(audioType: AudioType.radio, imageUrl: url),
          );
          expect(uri, isNull);
        }

        expect(FailedImageUrls.contains(url), isTrue);

        // Once blocked in FailedImageUrls, cache manager is no longer queried.
        final blockedUri = await service.createMediaControlsArtUri(
          audio: const Audio(audioType: AudioType.radio, imageUrl: url),
        );
        expect(blockedUri, isNull);
        verify(
          mockCacheManager.getFileStream(url, withProgress: false),
        ).called(FailedImageUrls.maxFailures + 1);
      },
    );

    test('returns null when audio has no artwork URL', () async {
      final uri = await service.createMediaControlsArtUri(
        audio: const Audio(audioType: AudioType.radio),
      );

      expect(uri, isNull);
      verifyZeroInteractions(mockCacheManager);
    });

    test(
      'returns cached local cover file URI without reading DB on cache hit',
      () async {
        final tempDir = await io.Directory.systemTemp.createTemp(
          'musicpod_cover_test_',
        );
        addTearDown(() => tempDir.delete(recursive: true));
        final audioFile = io.File('${tempDir.path}/track.mp3')
          ..writeAsBytesSync([]);

        const cacheKey = 'local_album_42';
        final cachedFile = MemoryFileSystem().file('/cache/local_album_42.png');
        when(mockCacheManager.getFileFromCache(cacheKey)).thenAnswer(
          (_) async => FileInfo(
            cachedFile,
            FileSource.Cache,
            DateTime.now().add(const Duration(days: 1)),
            cacheKey,
          ),
        );

        final uri = await service.createMediaControlsArtUri(
          audio: Audio(
            audioType: AudioType.local,
            path: audioFile.path,
            albumDbId: 42,
          ),
        );

        expect(uri, Uri.file(cachedFile.path, windows: isWindows));
        verify(mockCacheManager.getFileFromCache(cacheKey)).called(1);
        verifyZeroInteractions(mockDao);
      },
    );

    test(
      'stores local cover bytes in cache manager on cache miss and returns file URI',
      () async {
        final tempDir = await io.Directory.systemTemp.createTemp(
          'musicpod_cover_test_',
        );
        addTearDown(() => tempDir.delete(recursive: true));
        final audioFile = io.File('${tempDir.path}/track.mp3')
          ..writeAsBytesSync([]);

        const cacheKey = 'local_album_7';
        final coverBytes = Uint8List.fromList([1, 2, 3, 4]);
        final storedFile = MemoryFileSystem().file('/cache/local_album_7.png');

        when(
          mockCacheManager.getFileFromCache(cacheKey),
        ).thenAnswer((_) async => null);
        when(mockDao.getAlbumCover(7)).thenAnswer((_) async => coverBytes);
        when(
          mockCacheManager.putFile(
            cacheKey,
            coverBytes,
            key: cacheKey,
            fileExtension: 'png',
          ),
        ).thenAnswer((_) async => storedFile);

        final uri = await service.createMediaControlsArtUri(
          audio: Audio(
            audioType: AudioType.local,
            path: audioFile.path,
            albumDbId: 7,
          ),
        );

        expect(uri, Uri.file(storedFile.path, windows: isWindows));
        verify(mockDao.getAlbumCover(7)).called(1);
        verify(
          mockCacheManager.putFile(
            cacheKey,
            coverBytes,
            key: cacheKey,
            fileExtension: 'png',
          ),
        ).called(1);
      },
    );
  });
}
