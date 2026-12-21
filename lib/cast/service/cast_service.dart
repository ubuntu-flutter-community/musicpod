import 'dart:async';
import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:mime/mime.dart';
import 'package:upnp_client/didl.dart';
import 'package:upnp_client/upnp_client.dart';

import '../../common/data/audio.dart';
import '../../common/logging.dart';
import '../../extensions/object_x.dart';
import '../../local_audio/service/local_cover_service.dart';
import '../data/cast_change.dart';
import '../data/cast_device.dart';
import 'local_media_server.dart';

@lazySingleton
class CastService {
  CastService({
    required LocalMediaServer localMediaServer,
    required LocalCoverService localCoverService,
    required DeviceDiscoverer discoverer,
  }) : _localMediaServer = localMediaServer,
       _localCoverService = localCoverService,
       _discoverer = discoverer;

  final LocalMediaServer _localMediaServer;
  final LocalCoverService _localCoverService;
  final DeviceDiscoverer _discoverer;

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
  Audio? _lastAudio;
  Duration? _lastPosition;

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
      _discoverer.stop();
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
          _emit(CastVolumeChange(vol.toDouble().clamp(0.0, 100.0)));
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
    _lastAudio = null;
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

  Future<void> loadAndPlay(Audio audio, {Duration? startPosition}) async {
    final avTransport = _activeRenderer?.avTransport;
    if (avTransport == null) return;

    _expectingStop = true;
    _wasPlaying = false;
    _stoppedOnPause = false;
    _lastAudio = audio;
    _lastPosition = startPosition;

    final targetHost = _activeDevice?.host;
    String? mediaUri;
    String mimeType = 'audio/mpeg';

    if (audio.path != null) {
      final servedUri = await _localMediaServer.serveFile(
        audio.path!,
        targetHost: targetHost,
      );
      if (servedUri == null) {
        throw StateError(
          'Could not serve local file for casting: ${audio.path}',
        );
      }
      mediaUri = servedUri.toString();
      mimeType = lookupMimeType(audio.path!) ?? 'audio/mpeg';
    } else if (audio.url != null) {
      final parsedPath = Uri.tryParse(audio.url!)?.path ?? audio.url!;
      mimeType = lookupMimeType(parsedPath) ?? 'audio/mpeg';
      if (audio.isPodcast) {
        final proxiedUri = await _localMediaServer.serveRemoteUrl(
          audio.url!,
          targetHost: targetHost,
          mimeType: mimeType,
        );
        mediaUri = proxiedUri?.toString() ?? audio.url!;
      } else {
        mediaUri = audio.url!;
      }
    }

    if (mediaUri == null) {
      throw StateError('No playable URI for casting: ${audio.title}');
    }

    String? artUri = audio.imageUrl ?? audio.albumArtUrl;
    if (artUri == null && audio.canHaveLocalCover) {
      try {
        final bytes = await _localCoverService.getCover(
          albumId: audio.albumDbId!,
        );
        if (bytes != null) {
          final servedArt = await _localMediaServer.serveArtwork(
            bytes,
            mimeType: audio.pictureMimeType,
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

    final duration = audio.durationMs != null
        ? Duration(milliseconds: audio.durationMs!.round())
        : Duration.zero;

    final didl = MusicTrack(
      id: audio.path ?? audio.url ?? '0',
      uri: mediaUri,
      title: audio.title ?? '',
      artist: audio.artist,
      album: audio.album ?? audio.podcastTitle ?? '',
      duration: duration,
      artUri: artUri,
      protocolInfo: 'http-get:*:$mimeType:*',
    ).toXml();

    try {
      await avTransport.stop();
    } catch (_) {}

    await avTransport.setAVTransportURI(mediaUri, metadata: didl);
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
        !audio.isRadio) {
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
          _lastAudio?.isRadio != true) {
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
      if (_lastAudio != null) {
        Logger.w(
          'Renderer rejected Play ($e), reloading media',
          tag: '$CastService',
        );
        await loadAndPlay(_lastAudio!, startPosition: _lastPosition);
      } else {
        e.logError('UPnP play failed', tag: '$CastService', trace: s);
      }
    }
  }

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

  Future<void> seek(Duration position) async {
    final avTransport = _activeRenderer?.avTransport;
    if (avTransport == null) return;
    await avTransport.seek(SeekMode.relTime, formatUpnpDuration(position));
    _emit(CastTransportStateChange(isPlaying: _wasPlaying, position: position));
  }

  Future<void> setVolume(double volume) async {
    final renderingControl = _activeRenderer?.renderingControl;
    if (renderingControl == null) return;
    final clamped = volume.round().clamp(0, 100);
    await renderingControl.setVolume(volume: clamped);
    _emit(CastVolumeChange(clamped.toDouble()));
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
    await disconnect(stopRenderer: false);
    _discoverer.dispose();
    await _changesController.close();
  }
}

/// Formats a [Duration] into UPnP `H+:MM:SS` format.
String formatUpnpDuration(Duration duration) {
  final safe = duration.isNegative ? Duration.zero : duration;
  final hours = safe.inHours.toString().padLeft(2, '0');
  final minutes = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

/// Parses UPnP `H+:MM:SS(.fff)` duration strings, returning `null` if invalid.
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
