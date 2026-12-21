import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../common/data/audio.dart';
import '../../player/service/playback_backend.dart';
import '../data/cast_change.dart';
import '../data/cast_device.dart';
import 'cast_service.dart';

@lazySingleton
class UpnpCastBackend implements PlaybackBackend {
  UpnpCastBackend({required CastService castService})
    : _castService = castService;

  final CastService _castService;
  bool _isPlaying = false;
  double? _volume;

  bool get isCasting => _castService.isCasting;

  Future<void> connect(CastDevice device) => _castService.connect(device);

  Future<void> disconnect({bool stopRenderer = true}) {
    _isPlaying = false;
    return _castService.disconnect(stopRenderer: stopRenderer);
  }

  @override
  Stream<bool> get playingStream =>
      _castService.changes.where((e) => e is CastTransportStateChange).map((e) {
        final playing = (e as CastTransportStateChange).isPlaying;
        _isPlaying = playing;
        return playing;
      });

  @override
  Stream<Duration> get positionStream => _castService.changes
      .where((e) => e is CastTransportStateChange && e.position != null)
      .map((e) => (e as CastTransportStateChange).position!);

  @override
  Stream<Duration> get durationStream => _castService.changes
      .where((e) => e is CastTransportStateChange && e.duration != null)
      .map((e) => (e as CastTransportStateChange).duration!);

  @override
  Stream<Duration> get bufferStream => const Stream.empty();

  @override
  Stream<bool> get completedStream => _castService.changes
      .where((e) => e is CastTransportStateChange && e.completed)
      .map((_) => true);

  @override
  Stream<double> get volumeStream =>
      _castService.changes.where((e) => e is CastVolumeChange).map((e) {
        final vol = (e as CastVolumeChange).volume;
        _volume = vol;
        return vol;
      });

  @override
  Stream<double> get rateStream => const Stream.empty();

  @override
  Stream<String> get errorStream => _castService.changes
      .where((e) => e is CastErrorChange)
      .map((e) => (e as CastErrorChange).message);

  @override
  Stream<bool> get isVideoStream => const Stream.empty();

  @override
  double? get currentVolume => _volume;

  @override
  Future<void> open(Audio audio, {Duration? startPosition, double? volume}) =>
      _castService.loadAndPlay(audio, startPosition: startPosition);

  @override
  Future<void> play() => _castService.play();

  @override
  Future<void> pause() => _castService.pause();

  @override
  Future<void> playOrPause() =>
      _isPlaying ? _castService.pause() : _castService.play();

  @override
  Future<void> stop() => _castService.stop();

  @override
  Future<void> seek(Duration position) => _castService.seek(position);

  @override
  Future<void> setVolume(double volume) {
    _volume = volume;
    return _castService.setVolume(volume);
  }

  @override
  Future<void> setRate(double rate) async {}
}
