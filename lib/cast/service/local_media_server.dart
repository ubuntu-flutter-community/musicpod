import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../common/logging.dart';
import '../../extensions/object_x.dart';

/// Lightweight local HTTP server for streaming local audio files and artwork
/// to UPnP/DLNA MediaRenderers on the local network with HTTP Range support.
@lazySingleton
class LocalMediaServer {
  HttpServer? _server;
  String? _mediaToken;
  String? _mediaPath;
  String? _mediaMimeType;

  String? _proxyToken;
  Uri? _proxyTargetUri;
  String? _proxyMimeType;
  HttpClient? _proxyClient;

  String? _artToken;
  Uint8List? _artBytes;
  String? _artMimeType;

  final Random _random = Random.secure();

  bool get isRunning => _server != null;
  int? get port => _server?.port;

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

  Future<Uri?> serveFile(String filePath, {String? targetHost}) async {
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
    _mediaMimeType = lookupMimeType(filePath) ?? 'audio/mpeg';

    return Uri(
      scheme: 'http',
      host: ip,
      port: _server!.port,
      path: '/media/$token$ext',
    );
  }

  Future<Uri?> serveRemoteUrl(
    String remoteUrl, {
    String? targetHost,
    String? mimeType,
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
        mimeType ?? lookupMimeType(parsed.path) ?? 'audio/mpeg';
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

    return Uri(
      scheme: 'http',
      host: ip,
      port: _server!.port,
      path: '/proxy/$token$ext',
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

    final resolvedMime = mimeType ?? 'image/jpeg';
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
      scheme: 'http',
      host: ip,
      port: _server!.port,
      path: '/art/$token$ext',
    );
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
          path.startsWith('/media/$_mediaToken')) {
        await _serveMediaFile(request, File(_mediaPath!), _mediaMimeType!);
        return;
      }

      if (_proxyToken != null &&
          _proxyTargetUri != null &&
          path.startsWith('/proxy/$_proxyToken')) {
        await _serveProxiedUrl(request, _proxyTargetUri!, _proxyMimeType!);
        return;
      }

      if (_artToken != null &&
          _artBytes != null &&
          path.startsWith('/art/$_artToken')) {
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
    String fallbackMimeType,
  ) async {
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

      final upstreamResponse = await upstreamRequest.close();
      response.statusCode = upstreamResponse.statusCode;

      final contentType =
          upstreamResponse.headers.value(HttpHeaders.contentTypeHeader) ??
          fallbackMimeType;
      response.headers.set(HttpHeaders.contentTypeHeader, contentType);

      if (upstreamResponse.contentLength >= 0) {
        response.headers.set(
          HttpHeaders.contentLengthHeader,
          upstreamResponse.contentLength,
        );
      }

      final contentRange = upstreamResponse.headers.value(
        HttpHeaders.contentRangeHeader,
      );
      if (contentRange != null) {
        response.headers.set(HttpHeaders.contentRangeHeader, contentRange);
      }

      final acceptRanges =
          upstreamResponse.headers.value(HttpHeaders.acceptRangesHeader) ??
          'bytes';
      response.headers.set(HttpHeaders.acceptRangesHeader, acceptRanges);
      response.headers.set('transferMode.dlna.org', 'Streaming');
      response.headers.set(
        'contentFeatures.dlna.org',
        'DLNA.ORG_OP=01;DLNA.ORG_CI=0',
      );

      if (request.method != 'HEAD') {
        await response.addStream(upstreamResponse);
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
    response.headers.set('transferMode.dlna.org', 'Interactive');
    if (request.method != 'HEAD') {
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
    response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
    response.headers.set('transferMode.dlna.org', 'Streaming');
    response.headers.set(
      'contentFeatures.dlna.org',
      'DLNA.ORG_OP=01;DLNA.ORG_CI=0;DLNA.ORG_FLAGS=01700000000000000000000000000000',
    );

    final rangeHeader = request.headers.value(HttpHeaders.rangeHeader);
    if (rangeHeader != null && rangeHeader.startsWith('bytes=')) {
      final rangeSpec = rangeHeader.substring('bytes='.length).split(',').first;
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
            'bytes */$fileLength',
          );
          await response.close();
          return;
        }

        final chunkLength = rangeEnd - rangeStart + 1;
        response.statusCode = HttpStatus.partialContent;
        response.headers.set(HttpHeaders.contentLengthHeader, chunkLength);
        response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $rangeStart-$rangeEnd/$fileLength',
        );
        if (request.method != 'HEAD') {
          await response.addStream(file.openRead(rangeStart, rangeEnd + 1));
        }
        await response.close();
        return;
      }
    }

    response.statusCode = HttpStatus.ok;
    response.headers.set(HttpHeaders.contentLengthHeader, fileLength);
    if (request.method != 'HEAD') {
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
