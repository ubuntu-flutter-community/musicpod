import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:mime/mime.dart';
import 'package:upnp_client/upnp_client.dart';

import '../../common/logging.dart';
import '../../extensions/object_x.dart';
import '../../local_audio/service/local_cover_service.dart';
import '../../player/data/icy_meta_data.dart';
import '../../player/service/playback_backend.dart';
import '../data/cast_change.dart';
import '../data/cast_device.dart';
import '../data/dlna_constants.dart';
import 'local_media_server.dart';

@lazySingleton
class CastService implements PlaybackBackend {
  CastService({
    required LocalMediaServer localMediaServer,
    required LocalCoverService localCoverService,
    required DeviceDiscoverer discoverer,
  }) : _localMediaServer = localMediaServer,
       _localCoverService = localCoverService,
       _discoverer = discoverer {
    _icyMetaSub = _localMediaServer.icyMetadataStream.listen((meta) {
      if (isCasting) {
        _emit(CastIcyMetadataChange(meta));
      }
    });
  }

  final LocalMediaServer _localMediaServer;
  final LocalCoverService _localCoverService;
  final DeviceDiscoverer _discoverer;
  late final StreamSubscription<IcyMetaData> _icyMetaSub;

  final StreamController<CastChange> _changesController =
      StreamController<CastChange>.broadcast();

  Stream<CastChange> get changes => _changesController.stream;

  final Map<String, MediaRenderer> _renderersById = {};
  List<CastDevice> _devices = const [];
  List<CastDevice> get devices => _devices;

  CastDevice? _activeDevice;
  CastDevice? get activeDevice => _activeDevice;
  MediaRenderer? _activeRenderer;
  bool get isCasting => _activeRenderer != null;

  bool _isDiscovering = false;
  bool get isDiscovering => _isDiscovering;

  Timer? _pollTimer;
  bool _wasPlaying = false;
  bool _expectingStop = false;
  bool _stoppedOnPause = false;
  bool _isPolling = false;
  double? _volume;
  PlaybackSource? _lastSource;
  Duration? _lastPosition;

  @override
  Stream<bool> get playingStream =>
      changes.whereType<CastTransportStateChange>().map((e) => e.isPlaying);

  @override
  Stream<Duration> get positionStream => changes
      .whereType<CastTransportStateChange>()
      .where((e) => e.position != null)
      .map((e) => e.position!);

  @override
  Stream<Duration> get durationStream => changes
      .whereType<CastTransportStateChange>()
      .where((e) => e.duration != null)
      .map((e) => e.duration!);

  @override
  Stream<Duration> get bufferStream => const Stream.empty();

  @override
  Stream<bool> get completedStream => changes
      .whereType<CastTransportStateChange>()
      .where((e) => e.completed)
      .map((_) => true);

  @override
  Stream<double> get volumeStream =>
      changes.whereType<CastVolumeChange>().map((e) => e.volume);

  @override
  Stream<double> get rateStream => const Stream.empty();

  @override
  Stream<String> get errorStream =>
      changes.whereType<CastErrorChange>().map((e) => e.message);

  @override
  Stream<bool> get isVideoStream => const Stream.empty();

  @override
  Stream<IcyMetaData> get metadataStream =>
      changes.whereType<CastIcyMetadataChange>().map((e) => e.metadata);

  @override
  double? get currentVolume => _volume;

  @override
  Future<void> open(
    PlaybackSource source, {
    Duration? startPosition,
    double? volume,
  }) => _loadAndPlay(source, startPosition: startPosition);

  @override
  Future<void> playOrPause() => _wasPlaying ? pause() : play();

  @override
  Future<void> setRate(double rate) async {}

  void _emit(CastChange change) {
    if (!_changesController.isClosed) {
      _changesController.add(change);
    }
  }

  Future<void> discoverDevices({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    if (_isDiscovering) return;
    _isDiscovering = true;
    _emit(const CastDiscoveringChange(true));

    StreamSubscription<Device>? deviceSub;
    StreamSubscription<Never>? errorSub;

    try {
      errorSub = _discoverer.errors.listen(
        (_) {},
        onError: (Object e, StackTrace s) {
          Logger.w('UPnP discovery warning: $e', tag: '$CastService');
        },
      );

      deviceSub = _discoverer.devices.listen((device) {
        if (device is MediaRenderer && device.avTransport != null) {
          _registerRenderer(device);
        }
      });

      await _discoverer.start(addressTypes: const [InternetAddressType.IPv4]);
      final found = await _discoverer.getDevices(
        timeout: timeout,
        searchTarget: UpnpDeviceType.mediaRenderer.urn(),
      );

      for (final device in found) {
        if (device is MediaRenderer && device.avTransport != null) {
          _registerRenderer(device);
        }
      }
    } catch (e, s) {
      e.logError('UPnP device discovery failed', tag: '$CastService', trace: s);
      _emit(CastErrorChange(e.toString()));
    } finally {
      await deviceSub?.cancel();
      await errorSub?.cancel();
      try {
        _discoverer.stop();
      } catch (e) {
        Logger.w('UPnP discoverer stop warning: $e', tag: '$CastService');
      }
      _isDiscovering = false;
      _emit(const CastDiscoveringChange(false));
    }
  }

  void _registerRenderer(MediaRenderer renderer) {
    final castDevice = CastDevice.fromMediaRenderer(renderer);
    _renderersById[castDevice.id] = renderer;
    final updated =
        _renderersById.values.map(CastDevice.fromMediaRenderer).toList()..sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
    _devices = List.unmodifiable(updated);
    _emit(CastDevicesChange(_devices));
  }

  Future<void> connect(CastDevice device) async {
    final renderer = _renderersById[device.id];
    if (renderer == null || renderer.avTransport == null) {
      throw StateError('MediaRenderer not available: ${device.name}');
    }

    if (_activeDevice == device) return;

    if (_activeRenderer != null) {
      await disconnect(stopRenderer: true);
    }

    _activeDevice = device;
    _activeRenderer = renderer;
    _wasPlaying = false;
    _expectingStop = false;
    _emit(CastActiveDeviceChange(device));

    final renderingControl = renderer.renderingControl;
    if (renderingControl != null) {
      try {
        final vol = await renderingControl.getVolumeOrNull();
        if (vol != null) {
          _volume = vol.toDouble().clamp(0.0, 100.0);
          _emit(CastVolumeChange(_volume!));
        }
      } catch (e, s) {
        e.logError(
          'Failed to read initial renderer volume',
          tag: '$CastService',
          trace: s,
        );
      }
    }

    _startPolling();
  }

  Future<void> disconnect({bool stopRenderer = true}) async {
    _stopPolling();
    final renderer = _activeRenderer;
    _activeRenderer = null;
    _activeDevice = null;
    _wasPlaying = false;
    _expectingStop = true;
    _stoppedOnPause = false;
    _lastSource = null;
    _lastPosition = null;

    if (stopRenderer && renderer?.avTransport != null) {
      try {
        await renderer!.avTransport!.stop();
      } catch (e, s) {
        e.logError(
          'Failed to stop renderer on disconnect',
          tag: '$CastService',
          trace: s,
        );
      }
    }

    await _localMediaServer.stop();
    _emit(const CastActiveDeviceChange(null));
  }

  Future<void> _loadAndPlay(
    PlaybackSource source, {
    Duration? startPosition,
  }) async {
    final avTransport = _activeRenderer?.avTransport;
    if (avTransport == null) return;

    _expectingStop = true;
    _wasPlaying = false;
    _stoppedOnPause = false;
    _lastSource = source;
    _lastPosition = startPosition;

    final targetHost = _activeDevice?.host;
    String? mediaUri;
    String mimeType = 'audio/mpeg';
    var isProxied = false;

    final displayName = [
      if (source.artist != null && source.artist!.trim().isNotEmpty)
        source.artist!.trim(),
      if (source.title.trim().isNotEmpty) source.title.trim(),
    ].join(' - ');

    if (source.path != null) {
      final servedUri = await _localMediaServer.serveFile(
        source.path!,
        targetHost: targetHost,
        displayName: displayName.isNotEmpty ? displayName : null,
      );
      if (servedUri == null) {
        throw StateError(
          'Could not serve local file for casting: ${source.path}',
        );
      }
      mediaUri = servedUri.toString();
      mimeType = lookupMimeType(source.path!) ?? 'audio/mpeg';
    } else if (source.url != null) {
      final parsedUri = Uri.tryParse(source.url!);
      final parsedPath = parsedUri?.path ?? source.url!;
      mimeType =
          lookupMimeType(parsedPath) ??
          _mimeTypeFromCodec(source.codec) ??
          'audio/mpeg';
      final isHttps = parsedUri?.scheme.toLowerCase() == 'https';
      if (source.preferProxy || source.isLiveStream || isHttps) {
        final proxiedUri = await _localMediaServer.serveRemoteUrl(
          source.url!,
          targetHost: targetHost,
          mimeType: mimeType,
          extractIcyMetadata: source.isLiveStream,
          displayName: displayName.isNotEmpty ? displayName : null,
        );
        if (proxiedUri != null) {
          mediaUri = proxiedUri.toString();
          isProxied = true;
        } else {
          mediaUri = source.url!;
        }
      } else {
        mediaUri = source.url!;
      }
    }

    if (mediaUri == null) {
      throw StateError('No playable URI for casting: ${source.title}');
    }

    String? artUri = source.artUri;
    if (artUri == null && source.localCoverAlbumDbId != null) {
      try {
        final bytes = await _localCoverService.getCover(
          albumId: source.localCoverAlbumDbId!,
        );
        if (bytes != null) {
          final servedArt = await _localMediaServer.serveArtwork(
            bytes,
            mimeType: source.localCoverMimeType,
            targetHost: targetHost,
          );
          artUri = servedArt?.toString();
        }
      } catch (e, s) {
        e.logError(
          'Failed to serve local artwork for casting',
          tag: '$CastService',
          trace: s,
        );
      }
    }

    final duration = source.duration;

    String buildDidl(String uri) => buildDidlLiteMetadata(
      uri: uri,
      title: source.title,
      artist: source.artist,
      album: source.album,
      duration: duration,
      artUri: artUri,
      mimeType: mimeType,
      isRadio: source.isLiveStream,
    );

    try {
      await avTransport.stop();
    } catch (_) {}

    try {
      await avTransport.setAVTransportURI(
        mediaUri,
        metadata: buildDidl(mediaUri),
      );
    } on UPnPException catch (e) {
      if (!isProxied && source.path == null && source.url != null) {
        Logger.w(
          'Renderer rejected direct URI ($e), retrying via local proxy',
          tag: '$CastService',
        );
        final proxiedUri = await _localMediaServer.serveRemoteUrl(
          source.url!,
          targetHost: targetHost,
          mimeType: mimeType,
          displayName: displayName.isNotEmpty ? displayName : null,
        );
        if (proxiedUri != null) {
          mediaUri = proxiedUri.toString();
          await avTransport.setAVTransportURI(
            mediaUri,
            metadata: buildDidl(mediaUri),
          );
        } else {
          rethrow;
        }
      } else {
        rethrow;
      }
    }
    await avTransport.play();

    _expectingStop = false;
    _wasPlaying = true;
    _emit(
      CastTransportStateChange(
        isPlaying: true,
        position: startPosition ?? Duration.zero,
        duration: duration > Duration.zero ? duration : null,
      ),
    );

    if (startPosition != null &&
        startPosition > Duration.zero &&
        !source.isLiveStream) {
      try {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        await seek(startPosition);
      } catch (e, s) {
        e.logError(
          'Failed to seek to initial cast position',
          tag: '$CastService',
          trace: s,
        );
      }
    }
  }

  @override
  Future<void> play() async {
    final avTransport = _activeRenderer?.avTransport;
    if (avTransport == null) return;
    _expectingStop = false;
    final resumePos = _stoppedOnPause ? _lastPosition : null;
    _stoppedOnPause = false;
    try {
      await avTransport.play();
      _wasPlaying = true;
      _emit(CastTransportStateChange(isPlaying: true, position: resumePos));
      if (resumePos != null &&
          resumePos > Duration.zero &&
          _lastSource?.isLiveStream != true) {
        try {
          await Future<void>.delayed(const Duration(milliseconds: 400));
          await seek(resumePos);
        } catch (e, s) {
          e.logError(
            'Failed to seek to resumed cast position',
            tag: '$CastService',
            trace: s,
          );
        }
      }
    } on UPnPException catch (e, s) {
      if (_lastSource != null) {
        Logger.w(
          'Renderer rejected Play ($e), reloading media',
          tag: '$CastService',
        );
        await _loadAndPlay(_lastSource!, startPosition: _lastPosition);
      } else {
        e.logError('UPnP play failed', tag: '$CastService', trace: s);
      }
    }
  }

  @override
  Future<void> pause() async {
    final avTransport = _activeRenderer?.avTransport;
    if (avTransport == null) return;
    _expectingStop = true;
    try {
      await avTransport.pause();
      _stoppedOnPause = false;
    } on UPnPException catch (e) {
      // Check actual state first: if the renderer is already paused/stopped,
      // do not send Stop (which would reset its playback position).
      TransportState? currentState;
      try {
        currentState =
            (await avTransport.getTransportInfo()).currentTransportState;
      } catch (_) {}
      if (currentState != TransportState.pausedPlayback &&
          currentState != TransportState.stopped) {
        Logger.w(
          'Renderer rejected Pause ($e), falling back to Stop',
          tag: '$CastService',
        );
        try {
          await avTransport.stop();
          _stoppedOnPause = true;
        } catch (_) {}
      }
    }
    _wasPlaying = false;
    _emit(const CastTransportStateChange(isPlaying: false));
  }

  @override
  Future<void> stop() async {
    final avTransport = _activeRenderer?.avTransport;
    if (avTransport == null) return;
    _expectingStop = true;
    _wasPlaying = false;
    _lastPosition = Duration.zero;
    try {
      await avTransport.stop();
    } catch (e, s) {
      e.logError('Failed to stop cast playback', tag: '$CastService', trace: s);
    }
    _emit(
      const CastTransportStateChange(isPlaying: false, position: Duration.zero),
    );
  }

  @override
  Future<void> seek(Duration position) async {
    final avTransport = _activeRenderer?.avTransport;
    if (avTransport == null) return;
    await avTransport.seek(SeekMode.relTime, formatUpnpDuration(position));
    _emit(CastTransportStateChange(isPlaying: _wasPlaying, position: position));
  }

  @override
  Future<void> setVolume(double volume) async {
    final renderingControl = _activeRenderer?.renderingControl;
    if (renderingControl == null) return;
    final clamped = volume.round().clamp(0, 100);
    await renderingControl.setVolume(volume: clamped);
    _volume = clamped.toDouble();
    _emit(CastVolumeChange(_volume!));
  }

  void _startPolling() {
    _stopPolling();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _pollRenderer(),
    );
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> _pollRenderer() async {
    if (_isPolling || _activeRenderer == null) return;
    final avTransport = _activeRenderer!.avTransport;
    if (avTransport == null) return;

    _isPolling = true;
    try {
      final transportInfo = await avTransport.getTransportInfo();
      final positionInfo = await avTransport.getPositionInfo();

      final transportState = transportInfo.currentTransportState;
      final isPlaying =
          transportState == TransportState.playing ||
          transportState == TransportState.transitioning;
      final position = parseUpnpDuration(positionInfo.relTimeOrNull);
      final duration = parseUpnpDuration(positionInfo.trackDurationOrNull);
      if (position != null &&
          position > Duration.zero &&
          transportState == TransportState.playing) {
        _lastPosition = position;
      }

      final completed =
          _wasPlaying &&
          !_expectingStop &&
          (transportState == TransportState.stopped ||
              positionInfo.isEndOfMedia);

      if (transportState == TransportState.playing) {
        _wasPlaying = true;
        _expectingStop = false;
      } else if (completed) {
        _wasPlaying = false;
      }

      _emit(
        CastTransportStateChange(
          isPlaying: isPlaying,
          position: position,
          duration: duration,
          completed: completed,
        ),
      );
    } catch (e, s) {
      e.logError('UPnP renderer poll failed', tag: '$CastService', trace: s);
    } finally {
      _isPolling = false;
    }
  }

  @disposeMethod
  Future<void> dispose() async {
    await _icyMetaSub.cancel();
    await disconnect(stopRenderer: false);
    _discoverer.dispose();
    await _changesController.close();
  }
}

String? _mimeTypeFromCodec(String? codec) {
  final normalized = codec?.trim().toLowerCase();
  if (normalized == null || normalized.isEmpty) return null;
  if (normalized.contains('mp3')) return 'audio/mpeg';
  if (normalized.contains('aac')) return 'audio/aac';
  if (normalized.contains('ogg') || normalized.contains('vorbis')) {
    return 'audio/ogg';
  }
  if (normalized.contains('flac')) return 'audio/flac';
  if (normalized.contains('opus')) return 'audio/opus';
  return null;
}

/// Builds standards-compliant DIDL-Lite XML metadata for UPnP/DLNA renderers.
///
/// Uses `id="0"`, `parentID="-1"`, omits empty optional tags, sets both
/// `dc:creator` and `upnp:artist`, and includes DLNA protocolInfo flags so
/// strict renderers display track title, artist, album, and artwork instead of
/// falling back to the raw URI/IP.
@visibleForTesting
String buildDidlLiteMetadata({
  required String uri,
  required String title,
  String? artist,
  String? album,
  Duration duration = Duration.zero,
  String? artUri,
  String mimeType = 'audio/mpeg',
  bool isRadio = false,
}) {
  String esc(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  final upnpClass = isRadio
      ? 'object.item.audioItem.audioBroadcast'
      : 'object.item.audioItem.musicTrack';
  final contentFeatures = DlnaHeaders.contentFeaturesFor(isLiveStream: isRadio);
  final protocolInfo = 'http-get:*:$mimeType:$contentFeatures';

  final buf = StringBuffer()
    ..write(
      '<DIDL-Lite xmlns="urn:schemas-upnp-org:metadata-1-0/DIDL-Lite/" '
      'xmlns:dc="http://purl.org/dc/elements/1.1/" '
      'xmlns:upnp="urn:schemas-upnp-org:metadata-1-0/upnp/" '
      'xmlns:dlna="urn:schemas-dlna-org:metadata-1-0/">',
    )
    ..write('<item id="0" parentID="-1" restricted="1">')
    ..write(
      '<dc:title>${esc(title.isNotEmpty ? title : 'MusicPod')}</dc:title>',
    )
    ..write('<upnp:class>$upnpClass</upnp:class>');

  if (artist != null && artist.isNotEmpty) {
    final escapedArtist = esc(artist);
    buf
      ..write('<dc:creator>$escapedArtist</dc:creator>')
      ..write('<upnp:artist>$escapedArtist</upnp:artist>');
  }
  if (album != null && album.isNotEmpty) {
    buf.write('<upnp:album>${esc(album)}</upnp:album>');
  }
  if (artUri != null && artUri.isNotEmpty) {
    buf.write('<upnp:albumArtURI>${esc(artUri)}</upnp:albumArtURI>');
  }

  buf.write('<res protocolInfo="${esc(protocolInfo)}"');
  if (!isRadio && duration > Duration.zero) {
    buf.write(' duration="${formatUpnpDuration(duration)}"');
  }
  buf
    ..write('>${esc(uri)}</res>')
    ..write('</item></DIDL-Lite>');

  return buf.toString();
}

/// Formats a [Duration] into UPnP `H+:MM:SS` format.
@visibleForTesting
String formatUpnpDuration(Duration duration) {
  final safe = duration.isNegative ? Duration.zero : duration;
  final hours = safe.inHours.toString().padLeft(2, '0');
  final minutes = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

/// Parses UPnP `H+:MM:SS(.fff)` duration strings, returning `null` if invalid.
@visibleForTesting
Duration? parseUpnpDuration(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final parts = raw.split(':');
  if (parts.length != 3) return null;
  final hours = int.tryParse(parts[0]);
  final minutes = int.tryParse(parts[1]);
  final secParts = parts[2].split('.');
  final seconds = int.tryParse(secParts[0]);
  if (hours == null || minutes == null || seconds == null) return null;
  return Duration(hours: hours, minutes: minutes, seconds: seconds);
}
