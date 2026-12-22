import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../common/logging.dart';
import '../../extensions/object_x.dart';
import '../../player/data/icy_meta_data.dart';
import '../data/dlna_constants.dart';
import 'icy_stream_transformer.dart';

/// Lightweight local HTTP server for UPnP/DLNA casting.
///
/// UPnP/DLNA MediaRenderers cannot access the host's local filesystem and
/// often fail on HTTPS, redirects, or quirky radio servers — they expect a
/// plain HTTP URL on the LAN. This server bridges that gap:
///
/// - `/media/...`: Serves the active local audio file with HTTP `Range` support.
/// - `/proxy/...`: Proxies remote podcast/radio streams over plain HTTP
///   (handling HTTPS, redirects, and Icecast `HEAD` quirks) and extracts
///   inline ICY metadata for live radio.
/// - `/art/...`: Serves artwork bytes for renderers with a display.
///
/// Each active item is exposed under a random one-time token so only the
/// currently playing track is accessible.
@lazySingleton
class LocalMediaServer {
  static const _httpScheme = 'http';
  static const _mediaSegment = 'media';
  static const _proxySegment = 'proxy';
  static const _artSegment = 'art';
  static const _defaultAudioMime = 'audio/mpeg';
  static const _defaultArtworkMime = 'image/jpeg';
  static const _defaultAudioFileName = 'audio';
  static const _defaultStreamFileName = 'stream';
  static const _headMethod = 'HEAD';
  static const _rangeUnitBytes = 'bytes';
  static const _rangeBytesPrefix = 'bytes=';

  static final _invalidFileNameChars = RegExp(r'[/\\?%*:|"<>#]');
  static final _whitespaceRegex = RegExp(r'\s+');
  static final _repeatedUnderscoresRegex = RegExp(r'_+');

  HttpServer? _server;
  String? _mediaToken;
  String? _mediaPath;
  String? _mediaMimeType;

  String? _proxyToken;
  Uri? _proxyTargetUri;
  String? _proxyMimeType;
  bool _proxyExtractIcy = false;
  HttpClient? _proxyClient;

  final StreamController<IcyMetaData> _icyMetadataController =
      StreamController<IcyMetaData>.broadcast();

  Stream<IcyMetaData> get icyMetadataStream => _icyMetadataController.stream;

  String? _artToken;
  Uint8List? _artBytes;
  String? _artMimeType;

  final Random _random = Random.secure();

  Future<void> _ensureStarted() async {
    if (_server != null) return;
    final server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    _server = server;
    server.listen(
      _handleRequest,
      onError: (Object e, StackTrace s) {
        e.logError(
          'LocalMediaServer error',
          tag: '$LocalMediaServer',
          trace: s,
        );
      },
    );
    Logger.i(
      'LocalMediaServer listening on port ${server.port}',
      tag: '$LocalMediaServer',
    );
  }

  Future<Uri?> serveFile(
    String filePath, {
    String? targetHost,
    String? displayName,
  }) async {
    final file = File(filePath);
    if (!await file.exists()) {
      return null;
    }
    await _ensureStarted();
    final ip = await _resolveLocalIp(targetHost: targetHost);
    if (ip == null || _server == null) {
      return null;
    }

    final ext = p.extension(filePath);
    final token = _nextToken();
    _mediaToken = token;
    _mediaPath = filePath;
    _mediaMimeType = lookupMimeType(filePath) ?? _defaultAudioMime;
    _proxyToken = null;
    _proxyTargetUri = null;
    _proxyMimeType = null;
    _proxyExtractIcy = false;

    final fileName = _sanitizeUrlFileName(
      displayName ?? p.basenameWithoutExtension(filePath),
    );
    return Uri(
      scheme: _httpScheme,
      host: ip,
      port: _server!.port,
      pathSegments: [_mediaSegment, token, '$fileName$ext'],
    );
  }

  Future<Uri?> serveRemoteUrl(
    String remoteUrl, {
    String? targetHost,
    String? mimeType,
    bool extractIcyMetadata = false,
    String? displayName,
  }) async {
    final parsed = Uri.tryParse(remoteUrl);
    if (parsed == null || !parsed.hasScheme) {
      return null;
    }
    await _ensureStarted();
    final ip = await _resolveLocalIp(targetHost: targetHost);
    if (ip == null || _server == null) {
      return null;
    }

    final resolvedMime =
        mimeType ?? lookupMimeType(parsed.path) ?? _defaultAudioMime;
    final pathExt = p.extension(parsed.path);
    final ext = pathExt.isNotEmpty
        ? pathExt
        : switch (resolvedMime) {
            'audio/mp4' || 'audio/x-m4a' => '.m4a',
            'audio/ogg' => '.ogg',
            'audio/aac' => '.aac',
            _ => '.mp3',
          };
    final token = _nextToken();
    _proxyToken = token;
    _proxyTargetUri = parsed;
    _proxyMimeType = resolvedMime;
    _proxyExtractIcy = extractIcyMetadata;
    _mediaToken = null;
    _mediaPath = null;
    _mediaMimeType = null;

    final fileName = _sanitizeUrlFileName(
      displayName ?? _defaultStreamFileName,
    );
    return Uri(
      scheme: _httpScheme,
      host: ip,
      port: _server!.port,
      pathSegments: [_proxySegment, token, '$fileName$ext'],
    );
  }

  Future<Uri?> serveArtwork(
    Uint8List bytes, {
    String? mimeType,
    String? targetHost,
  }) async {
    if (bytes.isEmpty) return null;
    await _ensureStarted();
    final ip = await _resolveLocalIp(targetHost: targetHost);
    if (ip == null || _server == null) {
      return null;
    }

    final resolvedMime = mimeType ?? _defaultArtworkMime;
    final ext = switch (resolvedMime) {
      'image/png' => '.png',
      'image/webp' => '.webp',
      _ => '.jpg',
    };
    final token = _nextToken();
    _artToken = token;
    _artBytes = bytes;
    _artMimeType = resolvedMime;

    return Uri(
      scheme: _httpScheme,
      host: ip,
      port: _server!.port,
      path: '/$_artSegment/$token$ext',
    );
  }

  String _sanitizeUrlFileName(String raw) {
    final cleaned = raw
        .replaceAll(_invalidFileNameChars, ' ')
        .trim()
        .replaceAll(_whitespaceRegex, '_')
        .replaceAll(_repeatedUnderscoresRegex, '_');
    return cleaned.isEmpty ? _defaultAudioFileName : cleaned;
  }

  String _nextToken() {
    final value = _random.nextInt(1 << 30);
    final ts = DateTime.now().microsecondsSinceEpoch;
    return '${ts.toRadixString(36)}_${value.toRadixString(36)}';
  }

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      final path = request.uri.path;
      if (_mediaToken != null &&
          _mediaPath != null &&
          path.startsWith('/$_mediaSegment/$_mediaToken/')) {
        await _serveMediaFile(request, File(_mediaPath!), _mediaMimeType!);
        return;
      }

      if (_proxyToken != null &&
          _proxyTargetUri != null &&
          path.startsWith('/$_proxySegment/$_proxyToken/')) {
        await _serveProxiedUrl(
          request,
          _proxyTargetUri!,
          _proxyMimeType!,
          extractIcyMetadata: _proxyExtractIcy,
        );
        return;
      }

      if (_artToken != null &&
          _artBytes != null &&
          path.startsWith('/$_artSegment/$_artToken')) {
        await _serveArtworkBytes(request, _artBytes!, _artMimeType!);
        return;
      }

      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    } catch (e, s) {
      e.logError(
        'Failed to handle LocalMediaServer request',
        tag: '$LocalMediaServer',
        trace: s,
      );
      try {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
      } catch (_) {}
    }
  }

  Future<void> _serveProxiedUrl(
    HttpRequest request,
    Uri targetUri,
    String fallbackMimeType, {
    bool extractIcyMetadata = false,
  }) async {
    final response = request.response;
    final client = _proxyClient ??= HttpClient();

    try {
      final upstreamRequest = await client.openUrl(request.method, targetUri);
      upstreamRequest.followRedirects = true;
      upstreamRequest.maxRedirects = 10;

      final rangeHeader = request.headers.value(HttpHeaders.rangeHeader);
      if (rangeHeader != null) {
        upstreamRequest.headers.set(HttpHeaders.rangeHeader, rangeHeader);
      }
      if (extractIcyMetadata && request.method != _headMethod) {
        upstreamRequest.headers.set(
          IcyHeaders.requestMetaData,
          IcyHeaders.requestMetaDataEnabled,
        );
      }

      final upstreamResponse = await upstreamRequest.close();

      // Many Icecast/Shoutcast radio servers reject HEAD requests with 400/405
      // even though GET streams audio normally. Return a valid DLNA streaming
      // HEAD response so UPnP renderers accept SetAVTransportURI.
      if (request.method == _headMethod && upstreamResponse.statusCode >= 400) {
        await upstreamResponse.drain<void>();
        response.statusCode = HttpStatus.ok;
        response.headers.set(HttpHeaders.contentTypeHeader, fallbackMimeType);
        response.headers.set(
          DlnaHeaders.transferMode,
          DlnaHeaders.transferModeStreaming,
        );
        response.headers.set(
          DlnaHeaders.contentFeatures,
          DlnaHeaders.contentFeaturesLive,
        );
        await response.close();
        return;
      }

      response.statusCode = upstreamResponse.statusCode;

      final contentType =
          upstreamResponse.headers.value(HttpHeaders.contentTypeHeader) ??
          fallbackMimeType;
      response.headers.set(HttpHeaders.contentTypeHeader, contentType);

      final isLiveStream = upstreamResponse.contentLength < 0;
      if (!isLiveStream) {
        response.headers.set(
          HttpHeaders.contentLengthHeader,
          upstreamResponse.contentLength,
        );
      } else {
        response.bufferOutput = false;
      }

      final contentRange = upstreamResponse.headers.value(
        HttpHeaders.contentRangeHeader,
      );
      if (contentRange != null) {
        response.headers.set(HttpHeaders.contentRangeHeader, contentRange);
      }

      if (!isLiveStream) {
        final acceptRanges =
            upstreamResponse.headers.value(HttpHeaders.acceptRangesHeader) ??
            _rangeUnitBytes;
        response.headers.set(HttpHeaders.acceptRangesHeader, acceptRanges);
      }
      response.headers.set(
        DlnaHeaders.transferMode,
        DlnaHeaders.transferModeStreaming,
      );
      response.headers.set(
        DlnaHeaders.contentFeatures,
        DlnaHeaders.contentFeaturesFor(isLiveStream: isLiveStream),
      );

      if (request.method != _headMethod) {
        final metaInt = extractIcyMetadata
            ? int.tryParse(
                upstreamResponse.headers.value(IcyHeaders.metaInt) ?? '',
              )
            : null;
        if (metaInt != null && metaInt > 0) {
          final headers = upstreamResponse.headers;
          final audioStream = upstreamResponse.transform(
            IcyStreamTransformer(
              metaInt: metaInt,
              onIcyTitle: (title) {
                if (!_icyMetadataController.isClosed) {
                  _icyMetadataController.add(
                    IcyMetaData(
                      icyBr: headers.value(IcyHeaders.br) ?? '',
                      icyGenre: headers.value(IcyHeaders.genre) ?? '',
                      icyName: headers.value(IcyHeaders.name) ?? '',
                      icyUrl: headers.value(IcyHeaders.url) ?? '',
                      icyAudioInfo: headers.value(IcyHeaders.audioInfo) ?? '',
                      icyPub: headers.value(IcyHeaders.pub) ?? '',
                      icyDescription:
                          headers.value(IcyHeaders.description) ?? '',
                      icyTitle: title,
                    ),
                  );
                }
              },
            ),
          );
          await response.addStream(audioStream);
        } else {
          await response.addStream(upstreamResponse);
        }
      } else {
        await upstreamResponse.drain<void>();
      }
      await response.close();
    } catch (e, s) {
      e.logError(
        'Failed to proxy remote cast URL: $targetUri',
        tag: '$LocalMediaServer',
        trace: s,
      );
      try {
        response.statusCode = HttpStatus.badGateway;
        await response.close();
      } catch (_) {}
    }
  }

  Future<void> _serveArtworkBytes(
    HttpRequest request,
    Uint8List bytes,
    String mimeType,
  ) async {
    final response = request.response;
    response.headers.set(HttpHeaders.contentTypeHeader, mimeType);
    response.headers.set(HttpHeaders.contentLengthHeader, bytes.length);
    response.headers.set(
      DlnaHeaders.transferMode,
      DlnaHeaders.transferModeInteractive,
    );
    if (request.method != _headMethod) {
      response.add(bytes);
    }
    await response.close();
  }

  Future<void> _serveMediaFile(
    HttpRequest request,
    File file,
    String mimeType,
  ) async {
    final response = request.response;
    if (!await file.exists()) {
      response.statusCode = HttpStatus.notFound;
      await response.close();
      return;
    }

    final fileLength = await file.length();
    response.headers.set(HttpHeaders.contentTypeHeader, mimeType);
    response.headers.set(HttpHeaders.acceptRangesHeader, _rangeUnitBytes);
    response.headers.set(
      DlnaHeaders.transferMode,
      DlnaHeaders.transferModeStreaming,
    );
    response.headers.set(
      DlnaHeaders.contentFeatures,
      DlnaHeaders.contentFeaturesSeekable,
    );

    final rangeHeader = request.headers.value(HttpHeaders.rangeHeader);
    if (rangeHeader != null && rangeHeader.startsWith(_rangeBytesPrefix)) {
      final rangeSpec = rangeHeader
          .substring(_rangeBytesPrefix.length)
          .split(',')
          .first;
      final parts = rangeSpec.split('-');
      if (parts.length == 2) {
        final start = int.tryParse(parts[0].trim());
        final endParsed = int.tryParse(parts[1].trim());
        final rangeStart =
            start ?? (endParsed != null ? fileLength - endParsed : 0);
        final rangeEnd = start != null
            ? (endParsed ?? fileLength - 1)
            : fileLength - 1;

        if (rangeStart < 0 ||
            rangeStart >= fileLength ||
            rangeEnd < rangeStart ||
            rangeEnd >= fileLength) {
          response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
          response.headers.set(
            HttpHeaders.contentRangeHeader,
            '$_rangeUnitBytes */$fileLength',
          );
          await response.close();
          return;
        }

        final chunkLength = rangeEnd - rangeStart + 1;
        response.statusCode = HttpStatus.partialContent;
        response.headers.set(HttpHeaders.contentLengthHeader, chunkLength);
        response.headers.set(
          HttpHeaders.contentRangeHeader,
          '$_rangeUnitBytes $rangeStart-$rangeEnd/$fileLength',
        );
        if (request.method != _headMethod) {
          await response.addStream(file.openRead(rangeStart, rangeEnd + 1));
        }
        await response.close();
        return;
      }
    }

    response.statusCode = HttpStatus.ok;
    response.headers.set(HttpHeaders.contentLengthHeader, fileLength);
    if (request.method != _headMethod) {
      await response.addStream(file.openRead());
    }
    await response.close();
  }

  Future<String?> _resolveLocalIp({String? targetHost}) async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      final targetPrefix = _ipv4SubnetPrefix(targetHost);
      String? fallbackIp;

      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (addr.isLoopback || addr.isLinkLocal) continue;
          final ip = addr.address;
          if (targetPrefix != null && _ipv4SubnetPrefix(ip) == targetPrefix) {
            return ip;
          }
          fallbackIp ??= ip;
        }
      }
      return fallbackIp;
    } catch (e, s) {
      e.logError(
        'Failed to resolve local IPv4 address',
        tag: '$LocalMediaServer',
        trace: s,
      );
      return null;
    }
  }

  String? _ipv4SubnetPrefix(String? host) {
    if (host == null) return null;
    final parts = host.split('.');
    if (parts.length != 4) return null;
    return '${parts[0]}.${parts[1]}.${parts[2]}';
  }

  @disposeMethod
  Future<void> stop() async {
    _mediaToken = null;
    _mediaPath = null;
    _mediaMimeType = null;
    _proxyToken = null;
    _proxyTargetUri = null;
    _proxyMimeType = null;
    _proxyExtractIcy = false;
    _proxyClient?.close(force: true);
    _proxyClient = null;
    _artToken = null;
    _artBytes = null;
    _artMimeType = null;
    final server = _server;
    _server = null;
    if (server != null) {
      await server.close(force: true);
    }
  }
}
