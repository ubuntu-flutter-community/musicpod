import '../../common/data/audio.dart';

/// Transport-level playback abstraction used by [PlayerService].
///
/// Implementations encapsulate a concrete playback engine (e.g. local
/// `media_kit` or a remote UPnP/DLNA renderer) while [PlayerService] remains
/// the single owner of queue, metadata, persistence, and media controls.
abstract interface class PlaybackBackend {
  Stream<bool> get playingStream;
  Stream<Duration> get positionStream;
  Stream<Duration> get durationStream;
  Stream<Duration> get bufferStream;
  Stream<bool> get completedStream;
  Stream<double> get volumeStream;
  Stream<double> get rateStream;
  Stream<String> get errorStream;
  Stream<bool> get isVideoStream;

  double? get currentVolume;

  Future<void> open(Audio audio, {Duration? startPosition, double? volume});

  Future<void> play();
  Future<void> pause();
  Future<void> playOrPause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setVolume(double volume);
  Future<void> setRate(double rate);
}
