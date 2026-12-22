import '../data/icy_meta_data.dart';

/// Backend-agnostic media source descriptor passed to [PlaybackBackend.open].
class PlaybackSource {
  const PlaybackSource({
    this.path,
    this.url,
    this.title = '',
    this.artist,
    this.album,
    this.artUri,
    this.codec,
    this.localCoverAlbumDbId,
    this.localCoverMimeType,
    this.duration = Duration.zero,
    this.isLiveStream = false,
    this.preferProxy = false,
  });

  final String? path;
  final String? url;
  final String title;
  final String? artist;
  final String? album;
  final String? artUri;
  final String? codec;
  final int? localCoverAlbumDbId;
  final String? localCoverMimeType;
  final Duration duration;
  final bool isLiveStream;
  final bool preferProxy;
}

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
  Stream<IcyMetaData> get metadataStream;

  double? get currentVolume;

  Future<void> open(
    PlaybackSource source, {
    Duration? startPosition,
    double? volume,
  });

  Future<void> play();
  Future<void> pause();
  Future<void> playOrPause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setVolume(double volume);
  Future<void> setRate(double rate);
}
