import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:musicpod/cast/data/cast_change.dart';
import 'package:musicpod/cast/data/cast_device.dart';
import 'package:musicpod/cast/manager/cast_manager.dart';
import 'package:musicpod/cast/service/cast_service.dart';
import 'package:musicpod/cast/service/icy_stream_transformer.dart';
import 'package:musicpod/cast/service/local_media_server.dart';
import 'package:musicpod/dependencies.dart';
import 'package:musicpod/player/service/player_service.dart';

import 'cast_test.mocks.dart';

@GenerateMocks([CastService, PlayerService])
void main() {
  group('UPnP duration helpers', () {
    test('formatUpnpDuration formats durations as HH:MM:SS', () {
      expect(formatUpnpDuration(Duration.zero), '00:00:00');
      expect(
        formatUpnpDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '01:02:03',
      );
      expect(formatUpnpDuration(const Duration(seconds: -5)), '00:00:00');
    });

    test('parseUpnpDuration parses valid strings and rejects invalid ones', () {
      expect(
        parseUpnpDuration('01:23:45'),
        const Duration(hours: 1, minutes: 23, seconds: 45),
      );
      expect(
        parseUpnpDuration('0:05:10.500'),
        const Duration(minutes: 5, seconds: 10),
      );
      expect(parseUpnpDuration(null), isNull);
      expect(parseUpnpDuration(''), isNull);
      expect(parseUpnpDuration('NOT_IMPLEMENTED'), isNull);
      expect(parseUpnpDuration('12:34'), isNull);
    });

    test(
      'buildDidlLiteMetadata produces valid DIDL-Lite for track and radio',
      () {
        final trackXml = buildDidlLiteMetadata(
          uri: 'http://192.168.1.10:8080/media/1.mp3',
          title: 'Song & Title',
          artist: 'The Band',
          album: 'Great Album',
          duration: const Duration(minutes: 3, seconds: 42),
          artUri: 'http://192.168.1.10:8080/art/1.jpg',
          mimeType: 'audio/mpeg',
        );
        expect(trackXml, contains('id="0" parentID="-1" restricted="1"'));
        expect(trackXml, contains('<dc:title>Song &amp; Title</dc:title>'));
        expect(trackXml, contains('<dc:creator>The Band</dc:creator>'));
        expect(trackXml, contains('<upnp:artist>The Band</upnp:artist>'));
        expect(trackXml, contains('<upnp:album>Great Album</upnp:album>'));
        expect(
          trackXml,
          contains(
            '<upnp:albumArtURI>http://192.168.1.10:8080/art/1.jpg</upnp:albumArtURI>',
          ),
        );
        expect(trackXml, contains('duration="00:03:42"'));
        expect(trackXml, contains('object.item.audioItem.musicTrack'));

        final radioXml = buildDidlLiteMetadata(
          uri: 'http://192.168.1.10:8080/proxy/1.mp3',
          title: '6forty radio',
          isRadio: true,
        );
        expect(radioXml, contains('object.item.audioItem.audioBroadcast'));
        expect(radioXml, contains('DLNA.ORG_OP=00'));
        expect(radioXml, isNot(contains('duration=')));
        expect(radioXml, isNot(contains('<upnp:artist>')));
      },
    );
  });

  group('IcyStreamTransformer', () {
    test(
      'strips ICY metadata blocks and extracts StreamTitle cleanly',
      () async {
        const metaInt = 8;
        final audio1 = List<int>.generate(8, (i) => i + 1);
        const metaStr = "StreamTitle='Artist - Cool Song';";
        const metaPaddedLen = ((metaStr.length + 15) ~/ 16) * 16;
        final metaBlock = <int>[
          metaPaddedLen ~/ 16,
          ...metaStr.codeUnits,
          ...List<int>.filled(metaPaddedLen - metaStr.length, 0),
        ];
        final audio2 = List<int>.generate(8, (i) => i + 20);
        final emptyMetaBlock = <int>[0];
        final audio3 = List<int>.generate(5, (i) => i + 40);

        final combined = <int>[
          ...audio1,
          ...metaBlock,
          ...audio2,
          ...emptyMetaBlock,
          ...audio3,
        ];

        // Split into odd-sized chunks to test boundary handling
        final chunks = <List<int>>[];
        for (var i = 0; i < combined.length; i += 5) {
          final end = (i + 5) < combined.length ? i + 5 : combined.length;
          chunks.add(combined.sublist(i, end));
        }

        final extractedTitles = <String>[];
        final pureAudio = await Stream<List<int>>.fromIterable(chunks)
            .transform(
              IcyStreamTransformer(
                metaInt: metaInt,
                onIcyTitle: extractedTitles.add,
              ),
            )
            .fold<List<int>>(<int>[], (prev, chunk) => prev..addAll(chunk));

        expect(pureAudio, [...audio1, ...audio2, ...audio3]);
        expect(extractedTitles, ['Artist - Cool Song']);
      },
    );
  });

  group('LocalMediaServer', () {
    late LocalMediaServer server;
    late Directory tempDir;
    late File sampleFile;

    setUp(() async {
      server = LocalMediaServer();
      tempDir = await Directory.systemTemp.createTemp('musicpod_cast_test_');
      sampleFile = File('${tempDir.path}/sample.mp3');
      await sampleFile.writeAsBytes(List<int>.generate(64, (i) => i));
    });

    tearDown(() async {
      await server.stop();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'serves full file, byte range, artwork, and 404 for unknown paths',
      () async {
        final uri = await server.serveFile(sampleFile.path);
        if (uri == null) {
          // Skip HTTP assertions if running in an environment with no non-loopback IPv4 interface.
          return;
        }

        final client = HttpClient();
        addTearDown(client.close);

        // Loopback request to the bound port using the same path
        final localUri = uri.replace(
          host: InternetAddress.loopbackIPv4.address,
        );

        // Full GET
        final fullReq = await client.getUrl(localUri);
        final fullRes = await fullReq.close();
        final fullBytes = await fullRes.fold<List<int>>(
          <int>[],
          (prev, chunk) => prev..addAll(chunk),
        );
        expect(fullRes.statusCode, HttpStatus.ok);
        expect(fullRes.headers.value(HttpHeaders.acceptRangesHeader), 'bytes');
        expect(fullRes.headers.value('transferMode.dlna.org'), 'Streaming');
        expect(fullBytes.length, 64);

        // Range GET (bytes=10-19)
        final rangeReq = await client.getUrl(localUri);
        rangeReq.headers.set(HttpHeaders.rangeHeader, 'bytes=10-19');
        final rangeRes = await rangeReq.close();
        final rangeBytes = await rangeRes.fold<List<int>>(
          <int>[],
          (prev, chunk) => prev..addAll(chunk),
        );
        expect(rangeRes.statusCode, HttpStatus.partialContent);
        expect(
          rangeRes.headers.value(HttpHeaders.contentRangeHeader),
          'bytes 10-19/64',
        );
        expect(rangeBytes, List<int>.generate(10, (i) => i + 10));

        // Artwork GET
        final artBytes = Uint8List.fromList([1, 2, 3, 4]);
        final artUri = await server.serveArtwork(
          artBytes,
          mimeType: 'image/png',
        );
        expect(artUri, isNotNull);
        final localArtUri = artUri!.replace(
          host: InternetAddress.loopbackIPv4.address,
        );
        final artReq = await client.getUrl(localArtUri);
        final artRes = await artReq.close();
        final receivedArt = await artRes.fold<List<int>>(
          <int>[],
          (prev, chunk) => prev..addAll(chunk),
        );
        expect(artRes.statusCode, HttpStatus.ok);
        expect(artRes.headers.contentType?.mimeType, 'image/png');
        expect(receivedArt, artBytes);

        // Unknown path returns 404
        final notFoundReq = await client.getUrl(
          localUri.replace(path: '/media/invalid_token.mp3'),
        );
        final notFoundRes = await notFoundReq.close();
        await notFoundRes.drain<void>();
        expect(notFoundRes.statusCode, HttpStatus.notFound);
      },
    );

    test('proxies remote URLs with redirect and Range support', () async {
      final upstream = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => upstream.close(force: true));

      final payload = List<int>.generate(32, (i) => i + 100);
      upstream.listen((req) async {
        if (req.uri.path == '/redirect') {
          req.response.statusCode = HttpStatus.found;
          req.response.headers.set(HttpHeaders.locationHeader, '/episode.mp3');
          await req.response.close();
          return;
        }
        req.response.headers.set(HttpHeaders.contentTypeHeader, 'audio/mpeg');
        req.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
        final range = req.headers.value(HttpHeaders.rangeHeader);
        if (range == 'bytes=4-9') {
          req.response.statusCode = HttpStatus.partialContent;
          req.response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes 4-9/32',
          );
          req.response.headers.set(HttpHeaders.contentLengthHeader, 6);
          req.response.add(payload.sublist(4, 10));
        } else {
          req.response.statusCode = HttpStatus.ok;
          req.response.headers.set(HttpHeaders.contentLengthHeader, 32);
          req.response.add(payload);
        }
        await req.response.close();
      });

      final remoteUrl =
          'http://${InternetAddress.loopbackIPv4.address}:${upstream.port}/redirect';
      final proxyUri = await server.serveRemoteUrl(remoteUrl);
      if (proxyUri == null) return;

      final client = HttpClient();
      addTearDown(client.close);
      final localProxyUri = proxyUri.replace(
        host: InternetAddress.loopbackIPv4.address,
      );

      final rangeReq = await client.getUrl(localProxyUri);
      rangeReq.headers.set(HttpHeaders.rangeHeader, 'bytes=4-9');
      final rangeRes = await rangeReq.close();
      final bytes = await rangeRes.fold<List<int>>(
        <int>[],
        (prev, chunk) => prev..addAll(chunk),
      );
      expect(rangeRes.statusCode, HttpStatus.partialContent);
      expect(
        rangeRes.headers.value(HttpHeaders.contentRangeHeader),
        'bytes 4-9/32',
      );
      expect(bytes, payload.sublist(4, 10));
    });

    test(
      'returns 200 OK on HEAD when upstream Icecast rejects HEAD with 400',
      () async {
        final upstream = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => upstream.close(force: true));

        upstream.listen((req) async {
          if (req.method == 'HEAD') {
            req.response.statusCode = HttpStatus.badRequest;
            await req.response.close();
            return;
          }
          req.response.statusCode = HttpStatus.ok;
          req.response.headers.set(HttpHeaders.contentTypeHeader, 'audio/mpeg');
          req.response.add([1, 2, 3, 4]);
          await req.response.close();
        });

        final remoteUrl =
            'http://${InternetAddress.loopbackIPv4.address}:${upstream.port}/6forty';
        final proxyUri = await server.serveRemoteUrl(
          remoteUrl,
          mimeType: 'audio/mpeg',
        );
        if (proxyUri == null) return;

        final client = HttpClient();
        addTearDown(client.close);
        final localProxyUri = proxyUri.replace(
          host: InternetAddress.loopbackIPv4.address,
        );

        final headReq = await client.headUrl(localProxyUri);
        final headRes = await headReq.close();
        await headRes.drain<void>();
        expect(headRes.statusCode, HttpStatus.ok);
        expect(headRes.headers.contentType?.mimeType, 'audio/mpeg');
        expect(headRes.headers.value('transferMode.dlna.org'), 'Streaming');

        final getReq = await client.getUrl(localProxyUri);
        final getRes = await getReq.close();
        final body = await getRes.fold<List<int>>(
          <int>[],
          (prev, chunk) => prev..addAll(chunk),
        );
        expect(getRes.statusCode, HttpStatus.ok);
        expect(body, [1, 2, 3, 4]);
      },
    );

    test(
      'invalidates previous token when switching tracks or media types',
      () async {
        final secondFile = File('${tempDir.path}/second.mp3');
        await secondFile.writeAsBytes(List<int>.generate(16, (i) => i + 50));

        final upstream = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => upstream.close(force: true));
        upstream.listen((req) async {
          req.response.statusCode = HttpStatus.ok;
          req.response.headers.set(HttpHeaders.contentTypeHeader, 'audio/mpeg');
          req.response.add([9, 8, 7]);
          await req.response.close();
        });

        final file1Uri = await server.serveFile(sampleFile.path);
        if (file1Uri == null) return;

        final client = HttpClient();
        addTearDown(client.close);
        Uri toLoopback(Uri u) =>
            u.replace(host: InternetAddress.loopbackIPv4.address);

        Future<int> getStatus(Uri u) async {
          final req = await client.getUrl(toLoopback(u));
          final res = await req.close();
          await res.drain<void>();
          return res.statusCode;
        }

        // First file is reachable
        expect(await getStatus(file1Uri), HttpStatus.ok);

        // Switching to a second file invalidates the first file's token
        final file2Uri = (await server.serveFile(secondFile.path))!;
        expect(await getStatus(file1Uri), HttpStatus.notFound);
        expect(await getStatus(file2Uri), HttpStatus.ok);

        // Switching to a proxied remote URL invalidates the local file's token
        final remoteUrl =
            'http://${InternetAddress.loopbackIPv4.address}:${upstream.port}/stream';
        final proxyUri = (await server.serveRemoteUrl(remoteUrl))!;
        expect(await getStatus(file2Uri), HttpStatus.notFound);
        expect(await getStatus(proxyUri), HttpStatus.ok);

        // Switching back to a local file invalidates the proxy's token
        final file1AgainUri = (await server.serveFile(sampleFile.path))!;
        expect(await getStatus(proxyUri), HttpStatus.notFound);
        expect(await getStatus(file1AgainUri), HttpStatus.ok);
      },
    );
  });

  group('CastManager', () {
    late MockCastService mockCastService;
    late MockPlayerService mockPlayerService;
    late StreamController<CastChange> castChanges;
    late ProviderContainer container;

    const device = CastDevice(
      id: 'uuid-1',
      name: 'Living Room Speaker',
      manufacturer: 'AudioCo',
      modelName: 'Model X',
      supportsVolume: true,
    );

    setUp(() async {
      await GetIt.I.reset();
      mockCastService = MockCastService();
      mockPlayerService = MockPlayerService();
      castChanges = StreamController<CastChange>.broadcast(sync: true);

      when(mockCastService.changes).thenAnswer((_) => castChanges.stream);
      when(mockCastService.devices).thenReturn(const []);
      when(mockCastService.activeDevice).thenReturn(null);
      when(mockCastService.isDiscovering).thenReturn(false);
      when(mockCastService.discoverDevices()).thenAnswer((_) async {});
      when(mockPlayerService.connectCastDevice(any)).thenAnswer((_) async {});
      when(
        mockPlayerService.disconnectCastDevice(
          resumeLocally: anyNamed('resumeLocally'),
        ),
      ).thenAnswer((_) async {});

      di.registerSingleton<CastService>(mockCastService);
      di.registerSingleton<PlayerService>(mockPlayerService);

      container = ProviderContainer();
    });

    tearDown(() async {
      container.dispose();
      await castChanges.close();
      await GetIt.I.reset();
    });

    test('reacts to CastService change stream events', () {
      expect(container.read(castManagerProvider).devices, isEmpty);
      expect(container.read(castManagerProvider).isCasting, isFalse);

      castChanges.add(const CastDiscoveringChange(true));
      expect(container.read(castManagerProvider).isDiscovering, isTrue);

      castChanges.add(const CastDevicesChange([device]));
      expect(container.read(castManagerProvider).devices, [device]);

      castChanges.add(const CastActiveDeviceChange(device));
      expect(container.read(castManagerProvider).activeDevice, device);
      expect(container.read(castManagerProvider).isCasting, isTrue);

      castChanges.add(const CastActiveDeviceChange(null));
      expect(container.read(castManagerProvider).activeDevice, isNull);
      expect(container.read(castManagerProvider).isCasting, isFalse);

      castChanges.add(const CastDiscoveringChange(false));
      expect(container.read(castManagerProvider).isDiscovering, isFalse);
    });

    test('delegates discoverDevices, connect, and disconnect', () async {
      final notifier = container.read(castManagerProvider.notifier);

      await notifier.discoverDevices();
      verify(mockCastService.discoverDevices()).called(1);

      await notifier.connect(device);
      verify(mockPlayerService.connectCastDevice(device)).called(1);

      await notifier.disconnect(resumeLocally: true);
      verify(
        mockPlayerService.disconnectCastDevice(resumeLocally: true),
      ).called(1);
    });
  });
}
