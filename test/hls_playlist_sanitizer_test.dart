import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musicpod/player/service/hls_playlist_sanitizer.dart';

const _ardAlphaMasterManifest = '''
#EXTM3U
#EXT-X-VERSION:4
#EXT-X-INDEPENDENT-SEGMENTS
#EXT-X-STREAM-INF:BANDWIDTH=8500800,RESOLUTION=1920x1080,FRAME-RATE=50.000,AUDIO="program_audio",SUBTITLES="subs",HDCP-LEVEL=NONE
master1080p5000.m3u8
#EXT-X-I-FRAME-STREAM-INF:BANDWIDTH=4180000,RESOLUTION=1920x1080,URI="master1080p5000_I-Frame.m3u8"
#EXT-X-MEDIA:TYPE=SUBTITLES,NAME="Deutsch",DEFAULT=YES,AUTOSELECT=YES,FORCED=NO,LANGUAGE="de",GROUP-ID="subs",URI="mastersubs.m3u8"
#EXT-X-MEDIA:TYPE=AUDIO,LANGUAGE="de",NAME="Deutsch",AUTOSELECT=YES,DEFAULT=YES,CHANNELS="2",GROUP-ID="program_audio",URI="masteraudio1.m3u8"
#EXT-X-MEDIA:TYPE=AUDIO,LANGUAGE="klare sprache",NAME="Klare Sprache",AUTOSELECT=YES,DEFAULT=NO,CHANNELS="2",GROUP-ID="program_audio",URI="masteraudio2.m3u8"
''';

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;
  int requestCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requestCount++;
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('HlsPlaylistSanitizer.isHlsUrl', () {
    test('accepts http and https m3u8 URLs with optional query parameters', () {
      expect(
        HlsPlaylistSanitizer.isHlsUrl(
          'https://mcdn.br.de/br/fs/ard_alpha/hls/de/master.m3u8',
        ),
        isTrue,
      );
      expect(
        HlsPlaylistSanitizer.isHlsUrl(
          'http://example.com/live/STREAM.M3U8?token=abc',
        ),
        isTrue,
      );
    });

    test('rejects non-HLS and non-HTTP URLs', () {
      expect(
        HlsPlaylistSanitizer.isHlsUrl('https://stream.example.com/radio.mp3'),
        isFalse,
      );
      expect(HlsPlaylistSanitizer.isHlsUrl('file:///tmp/master.m3u8'), isFalse);
      expect(HlsPlaylistSanitizer.isHlsUrl('not a url'), isFalse);
    });
  });

  group('HlsPlaylistSanitizer.sanitizeManifest', () {
    final baseUri = Uri.parse(
      'https://mcdn.br.de/br/fs/ard_alpha/hls/de/master.m3u8',
    );

    test('strips subtitle tracks and resolves relative URIs', () {
      final sanitized = HlsPlaylistSanitizer.sanitizeManifest(
        _ardAlphaMasterManifest,
        baseUri,
      );

      expect(sanitized, isNotNull);
      expect(sanitized, isNot(contains('TYPE=SUBTITLES')));
      expect(sanitized, isNot(contains('mastersubs.m3u8')));
      expect(sanitized, isNot(contains('SUBTITLES="subs"')));
      expect(
        sanitized,
        contains(
          'https://mcdn.br.de/br/fs/ard_alpha/hls/de/master1080p5000.m3u8',
        ),
      );
      expect(
        sanitized,
        contains(
          'URI="https://mcdn.br.de/br/fs/ard_alpha/hls/de/master1080p5000_I-Frame.m3u8"',
        ),
      );
      expect(
        sanitized,
        contains(
          'URI="https://mcdn.br.de/br/fs/ard_alpha/hls/de/masteraudio1.m3u8"',
        ),
      );
      expect(
        sanitized,
        contains(
          'URI="https://mcdn.br.de/br/fs/ard_alpha/hls/de/masteraudio2.m3u8"',
        ),
      );
    });

    test('strips SUBTITLES attribute when it appears first in STREAM-INF', () {
      const manifest = '''
#EXTM3U
#EXT-X-STREAM-INF:SUBTITLES="subs",BANDWIDTH=1000000
video.m3u8
#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="subs",NAME="DE",URI="subs.m3u8"
''';

      final sanitized = HlsPlaylistSanitizer.sanitizeManifest(
        manifest,
        baseUri,
      );

      expect(sanitized, isNotNull);
      expect(sanitized, contains('#EXT-X-STREAM-INF:BANDWIDTH=1000000'));
      expect(sanitized, isNot(contains('SUBTITLES=')));
    });

    test('handles UTF-8 BOM prefix', () {
      final sanitized = HlsPlaylistSanitizer.sanitizeManifest(
        '\uFEFF$_ardAlphaMasterManifest',
        baseUri,
      );

      expect(sanitized, isNotNull);
      expect(sanitized, startsWith('#EXTM3U'));
    });

    test('returns null when manifest has no subtitle tracks', () {
      const manifest = '''
#EXTM3U
#EXT-X-STREAM-INF:BANDWIDTH=1000000
video.m3u8
''';

      expect(HlsPlaylistSanitizer.sanitizeManifest(manifest, baseUri), isNull);
    });

    test('returns null for non-HLS content', () {
      expect(
        HlsPlaylistSanitizer.sanitizeManifest('<html>not hls</html>', baseUri),
        isNull,
      );
    });
  });

  group('HlsPlaylistSanitizer.resolvePlayableUri', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('hls_sanitizer_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'returns non-HLS URL unchanged without issuing HTTP requests',
      () async {
        final adapter = _FakeHttpClientAdapter(
          (_) async => ResponseBody.fromString('', 200),
        );
        final dio = Dio()..httpClientAdapter = adapter;
        final sanitizer = HlsPlaylistSanitizer(dio: dio);

        const url = 'https://stream.example.com/live.mp3';
        final resolved = await sanitizer.resolvePlayableUri(
          url,
          tempDir: tempDir,
        );

        expect(resolved, url);
        expect(adapter.requestCount, 0);
      },
    );

    test(
      'writes sanitized local m3u8 file and cleans it up on next call or cleanup',
      () async {
        final adapter = _FakeHttpClientAdapter(
          (_) async => ResponseBody.fromString(
            _ardAlphaMasterManifest,
            200,
            headers: {
              Headers.contentTypeHeader: ['application/vnd.apple.mpegurl'],
            },
          ),
        );
        final dio = Dio()..httpClientAdapter = adapter;
        final sanitizer = HlsPlaylistSanitizer(dio: dio);

        const url = 'https://mcdn.br.de/br/fs/ard_alpha/hls/de/master.m3u8';
        final resolved = await sanitizer.resolvePlayableUri(
          url,
          tempDir: tempDir,
        );

        expect(resolved, startsWith('file://'));
        final file = File.fromUri(Uri.parse(resolved));
        expect(await file.exists(), isTrue);
        final written = await file.readAsString(encoding: utf8);
        expect(written, isNot(contains('TYPE=SUBTITLES')));
        expect(
          written,
          contains(
            'https://mcdn.br.de/br/fs/ard_alpha/hls/de/master1080p5000.m3u8',
          ),
        );

        await sanitizer.cleanup();
        expect(await file.exists(), isFalse);
      },
    );

    test('returns original URL when playlist has no subtitle tracks', () async {
      final adapter = _FakeHttpClientAdapter(
        (_) async => ResponseBody.fromString(
          '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1000\nvideo.m3u8\n',
          200,
        ),
      );
      final dio = Dio()..httpClientAdapter = adapter;
      final sanitizer = HlsPlaylistSanitizer(dio: dio);

      const url = 'https://example.com/live/master.m3u8';
      final resolved = await sanitizer.resolvePlayableUri(
        url,
        tempDir: tempDir,
      );

      expect(resolved, url);
      expect(tempDir.listSync(), isEmpty);
    });

    test('falls back to original URL on HTTP error', () async {
      final adapter = _FakeHttpClientAdapter(
        (_) async => ResponseBody.fromString('error', 503),
      );
      final dio = Dio()..httpClientAdapter = adapter;
      final sanitizer = HlsPlaylistSanitizer(dio: dio);

      const url = 'https://mcdn.br.de/br/fs/ard_alpha/hls/de/master.m3u8';
      final resolved = await sanitizer.resolvePlayableUri(
        url,
        tempDir: tempDir,
      );

      expect(resolved, url);
    });

    test(
      'discards stale in-flight sanitization when a newer call starts',
      () async {
        final slowRequest = Completer<ResponseBody>();
        final adapter = _FakeHttpClientAdapter((options) {
          if (options.uri.path.contains('slow')) {
            return slowRequest.future;
          }
          return Future.value(
            ResponseBody.fromString(_ardAlphaMasterManifest, 200),
          );
        });
        final dio = Dio()..httpClientAdapter = adapter;
        final sanitizer = HlsPlaylistSanitizer(dio: dio);

        const slowUrl = 'https://example.com/slow/master.m3u8';
        const fastUrl = 'https://example.com/fast/master.m3u8';

        final slowFuture = sanitizer.resolvePlayableUri(
          slowUrl,
          tempDir: tempDir,
        );
        final fastResult = await sanitizer.resolvePlayableUri(
          fastUrl,
          tempDir: tempDir,
        );

        slowRequest.complete(
          ResponseBody.fromString(_ardAlphaMasterManifest, 200),
        );
        final slowResult = await slowFuture;

        expect(fastResult, startsWith('file://'));
        expect(slowResult, slowUrl);
        expect(tempDir.listSync().length, 1);

        await sanitizer.cleanup();
        expect(tempDir.listSync(), isEmpty);
      },
    );
  });
}
