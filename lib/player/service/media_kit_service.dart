import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:media_kit/media_kit.dart' hide PlayerState;
import 'package:media_kit_video/media_kit_video.dart';

import '../data/icy_meta_data.dart';
import '../data/observe_property/observe_property.dart';
import '../data/play_timeout_exception.dart';
import 'hls_playlist_sanitizer.dart';
import 'playback_backend.dart';

@lazySingleton
class MediaKitService implements PlaybackBackend {
  MediaKitService({
    required VideoController controller,
    required HlsPlaylistSanitizer hlsPlaylistSanitizer,
  }) : _controller = controller,
       _hlsPlaylistSanitizer = hlsPlaylistSanitizer;

  final VideoController _controller;
  final HlsPlaylistSanitizer _hlsPlaylistSanitizer;
  final StreamController<IcyMetaData> _metadataController =
      StreamController<IcyMetaData>.broadcast();
  Timer? _metadataDebounceTimer;
  bool _observeLiveMetadata = false;

  Player get _player => _controller.player;

  @override
  Stream<bool> get playingStream => _player.stream.playing;

  @override
  Stream<Duration> get positionStream => _player.stream.position;

  @override
  Stream<Duration> get durationStream => _player.stream.duration;

  @override
  Stream<Duration> get bufferStream => _player.stream.buffer;

  @override
  Stream<bool> get completedStream => _player.stream.completed;

  @override
  Stream<double> get volumeStream => _player.stream.volume;

  @override
  Stream<double> get rateStream => _player.stream.rate;

  @override
  Stream<String> get errorStream => _player.stream.error;

  @override
  Stream<bool> get isVideoStream => _player.stream.tracks.map(
    (tracks) => tracks.video.any((track) => (track.fps ?? 0) > 1),
  );

  @override
  Stream<IcyMetaData> get metadataStream => _metadataController.stream;

  void _setObserveMetadata(bool observe) {
    _metadataDebounceTimer?.cancel();
    if (!observe) {
      unawaited(
        observeProperty(
          property: 'metadata',
          platform: _player.platform,
          listener: null,
        ),
      );
      return;
    }
    _metadataDebounceTimer = Timer(const Duration(milliseconds: 300), () {
      unawaited(
        observeProperty(
          property: 'metadata',
          platform: _player.platform,
          listener: _onRawMetadata,
        ),
      );
    });
  }

  Future<void> _onRawMetadata(String data) async {
    if (!data.contains('icy-title') || _metadataController.isClosed) {
      return;
    }
    _metadataController.add(IcyMetaData.fromJson(data));
  }

  @override
  double? get currentVolume {
    try {
      return _player.state.volume;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> open(
    PlaybackSource source, {
    Duration? startPosition,
    double? volume,
  }) async {
    await _hlsPlaylistSanitizer.cleanup();

    final uri = switch (source) {
      PlaybackSource(:final path?) => 'file://$path',
      PlaybackSource(:final url?, isLiveStream: true) =>
        await _hlsPlaylistSanitizer.resolvePlayableUri(url),
      PlaybackSource(:final url?) => url,
      _ => throw Exception('No valid media source found for: ${source.title}'),
    };

    await _player
        .open(Media(uri))
        .timeout(
          PlayTimeoutException.timeoutDuration,
          onTimeout: () {
            throw PlayTimeoutException();
          },
        );
    await _player.play();
    _player.state.tracks; // trigger tracks stream to check if it's a video
    _observeLiveMetadata = source.isLiveStream;
    _setObserveMetadata(_observeLiveMetadata);

    if (startPosition != null && !source.isLiveStream) {
      final tempVol = volume ?? currentVolume ?? 100.0;
      await _player.setVolume(0);
      await Future<void>.delayed(const Duration(seconds: 3));
      await _player.seek(startPosition);
      await _player.setVolume(tempVol);
    }
  }

  @override
  Future<void> play() async {
    await _player.play();
    if (_observeLiveMetadata) {
      _setObserveMetadata(true);
    }
  }

  @override
  Future<void> pause() async {
    _setObserveMetadata(false);
    await _player.pause();
  }

  @override
  Future<void> playOrPause() async {
    final willPlay = !_player.state.playing;
    await _player.playOrPause();
    _setObserveMetadata(_observeLiveMetadata && willPlay);
  }

  @override
  Future<void> stop() async {
    _observeLiveMetadata = false;
    _setObserveMetadata(false);
    await _player.stop();
    await _hlsPlaylistSanitizer.cleanup();
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> setRate(double rate) => _player.setRate(rate);

  Future<void> dispose() async {
    _observeLiveMetadata = false;
    _setObserveMetadata(false);
    await _metadataController.close();
    await _player.dispose();
    await _hlsPlaylistSanitizer.cleanup();
  }
}
