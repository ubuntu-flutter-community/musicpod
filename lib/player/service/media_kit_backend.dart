import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:media_kit/media_kit.dart' hide PlayerState;
import 'package:media_kit_video/media_kit_video.dart';

import '../../common/data/audio.dart';
import '../../common/data/audio_type.dart';
import '../data/play_timeout_exception.dart';
import 'playback_backend.dart';

@lazySingleton
class MediaKitBackend implements PlaybackBackend {
  MediaKitBackend({required VideoController controller})
    : _controller = controller;

  final VideoController _controller;

  VideoController get controller => _controller;
  Player get player => _controller.player;

  @override
  Stream<bool> get playingStream => player.stream.playing;

  @override
  Stream<Duration> get positionStream => player.stream.position;

  @override
  Stream<Duration> get durationStream => player.stream.duration;

  @override
  Stream<Duration> get bufferStream => player.stream.buffer;

  @override
  Stream<bool> get completedStream => player.stream.completed;

  @override
  Stream<double> get volumeStream => player.stream.volume;

  @override
  Stream<double> get rateStream => player.stream.rate;

  @override
  Stream<String> get errorStream => player.stream.error;

  @override
  Stream<bool> get isVideoStream => player.stream.tracks.map(
    (tracks) => tracks.video.any((track) => (track.fps ?? 0) > 1),
  );

  @override
  double? get currentVolume {
    try {
      return player.state.volume;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> open(
    Audio audio, {
    Duration? startPosition,
    double? volume,
  }) async {
    final Media? media = audio.path != null
        ? Media('file://${audio.path!}')
        : (audio.url != null)
        ? Media(audio.url!)
        : null;

    if (media == null) {
      throw Exception('No valid media source found for audio: ${audio.title}');
    }

    await player
        .open(media)
        .timeout(
          PlayTimeoutException.timeoutDuration,
          onTimeout: () {
            throw PlayTimeoutException();
          },
        );
    await player.play();
    player.state.tracks; // trigger tracks stream to check if it's a video

    if (startPosition != null && audio.audioType != AudioType.radio) {
      final tempVol = volume ?? currentVolume ?? 100.0;
      await player.setVolume(0);
      await Future<void>.delayed(const Duration(seconds: 3));
      await player.seek(startPosition);
      await player.setVolume(tempVol);
    }
  }

  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> playOrPause() => player.playOrPause();

  @override
  Future<void> stop() => player.stop();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> setVolume(double volume) => player.setVolume(volume);

  @override
  Future<void> setRate(double rate) => player.setRate(rate);

  Future<void> dispose() => player.dispose();
}
