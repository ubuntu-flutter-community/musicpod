// ignore_for_file: unnecessary_parenthesis

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:media_kit/media_kit.dart' show PlaylistMode;

import '../../cast/data/cast_device.dart';
import '../../cast/service/cast_service.dart';
import '../../common/data/audio.dart';
import '../../common/data/audio_type.dart';
import '../../common/logging.dart';
import '../../extensions/color_x.dart';
import '../../expose/service/expose_service.dart';
import '../../extensions/media_file_x.dart';
import '../../extensions/string_x.dart';
import '../../local_audio/service/local_cover_service.dart';
import '../../podcasts/service/podcast_service.dart';
import '../../radio/service/online_art_service.dart';
import '../../settings/data/shared_preferences_keys.dart';
import '../../settings/service/settings_service.dart';
import '../data/audio_playback_source_x.dart';
import '../data/icy_meta_data.dart';
import '../data/player_change.dart';
import '../data/queue.dart';
import '../persistence/player_dao.dart';
import 'media_kit_service.dart';
import 'playback_backend.dart';

@singleton
// Note: to detach the player service from the actual library to play media
// this service contains a lot of fields and streams
// that might look like overhead, but helps if we ever need to change the library or the way we play media in the future.
// This also has the advantage that we can use our own type for the media files: [Audio] instead
// of the library's [Media] type
// but this also means that we need our own [Queue] type instead of the library's [Playlist] type
class PlayerService {
  PlayerService({
    required MediaKitService mediaKitService,
    required CastService castService,
    required ExposeService exposeService,
    required LocalCoverService localCoverService,
    required PodcastService podcastService,
    required PlayerDao dao,
    required SettingsService settingsService,
    required OnlineArtService onlineArtService,
  }) : _localBackend = mediaKitService,
       _castBackend = castService,
       _backend = mediaKitService,
       _exposeService = exposeService,
       _localCoverService = localCoverService,
       _podcastService = podcastService,
       _dao = dao,
       _settingsService = settingsService,
       _onlineArtService = onlineArtService;

  // External dependencies
  final MediaKitService _localBackend;
  final CastService _castBackend;
  final ExposeService _exposeService;
  final LocalCoverService _localCoverService;
  final PodcastService _podcastService;
  final PlayerDao _dao;
  final SettingsService _settingsService;
  final OnlineArtService _onlineArtService;

  PlaybackBackend _backend;

  // Helper stream subscriptions
  StreamSubscription<bool>? _isPlayingSub;
  StreamSubscription<Duration>? _durationSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration>? _bufferSub;
  StreamSubscription<bool>? _isCompletedSub;
  StreamSubscription<double>? _volumeSub;
  StreamSubscription<bool>? _isVideoSub;
  StreamSubscription<double>? _rateSub;
  StreamSubscription<String>? _errorSub;
  StreamSubscription<IcyMetaData>? _metadataSub;
  Timer? _errorDebounceTimer;

  // Used to notify whoever is listening
  final _changesController = StreamController<PlayerChange>.broadcast();
  Stream<PlayerChange> get changes => _changesController.stream;

  /// All stream subscriptions and the initial [PlayerState] are set here
  @PostConstruct(preResolve: true)
  Future<void> init() async {
    await _bindBackend(_backend);

    if (_audio == null && _firstPlay) {
      await _loadPlayerState();

      await _loadLastPositions();
    }
  }

  Future<void> _bindBackend(PlaybackBackend backend) async {
    await _unbindBackend();
    _backend = backend;

    _isPlayingSub = backend.playingStream.listen(setIsPlaying);

    _errorSub = backend.errorStream.listen((event) {
      Logger.w('playback error: $event', tag: '$PlayerService');
      _errorDebounceTimer?.cancel();
      _errorDebounceTimer = Timer(const Duration(seconds: 2), () {
        if (!_isPlaying) {
          _messageController.addError(event);
        }
      });
    });

    _durationSub = backend.durationStream.listen((newDuration) {
      if (newDuration.inSeconds != 0) {
        setDuration(newDuration);
      }
    });

    _positionSub = backend.positionStream.listen(setPosition);
    _bufferSub = backend.bufferStream.listen(setBuffer);

    _isCompletedSub = backend.completedStream.listen((value) async {
      if (value) {
        await _handleTrackCompleted();
      }
    });

    final initialVol = backend.currentVolume;
    if (initialVol != null) {
      _volume = initialVol;
    }

    _volumeSub = backend.volumeStream.listen((value) {
      _volume = value;
      _changesController.add(VolumeChange(_volume));
    });

    _rateSub = backend.rateStream.listen((value) {
      _rate = value;
      _changesController.add(RateChange(_rate));
    });

    _isVideoSub = backend.isVideoStream.listen(_setIsVideo);
    _metadataSub = backend.metadataStream.listen((meta) {
      unawaited(digestIcyMetaData(meta));
    });
  }

  Future<void> _unbindBackend() async {
    await _isPlayingSub?.cancel();
    _isPlayingSub = null;
    await _positionSub?.cancel();
    _positionSub = null;
    await _durationSub?.cancel();
    _durationSub = null;
    await _isCompletedSub?.cancel();
    _isCompletedSub = null;
    await _volumeSub?.cancel();
    _volumeSub = null;
    await _isVideoSub?.cancel();
    _isVideoSub = null;
    await _rateSub?.cancel();
    _rateSub = null;
    await _bufferSub?.cancel();
    _bufferSub = null;
    await _errorSub?.cancel();
    _errorSub = null;
    await _metadataSub?.cancel();
    _metadataSub = null;
  }

  /// All subscriptions, native media trays and the pause timer need to be closed and disposed
  Future<void> dispose({required bool disposePlayer}) async {
    await _unbindBackend();
    _errorDebounceTimer?.cancel();
    _errorDebounceTimer = null;
    _timer?.cancel();
    _timer = null;
    if (disposePlayer) {
      await _localBackend.dispose();
    }
  }

  Queue? _oldQueue;
  Queue _queue = const Queue.empty();
  Queue get queue => _queue;
  void setQueue(Queue value) {
    if (value.audios.isEmpty) return;
    _queue = value;
    _changesController.add(QueueChange(_queue));
  }

  bool _queueAutoScroll = true;
  bool get queueAutoScroll => _queueAutoScroll;
  void toggleQueueAutoScroll() {
    _queueAutoScroll = !_queueAutoScroll;
    _changesController.add(const ResetChange());
  }

  void clearQueue() {
    if (_audio != null) {
      _queue = Queue(name: _queue.name, audios: [_audio!]);
      _nextAudio = _audio;
    } else {
      _queue = const Queue.empty();
      _nextAudio = null;
    }
    _oldQueue = const Queue.empty();
    _changesController.add(QueueChange(_queue));
  }

  Audio? _audio;
  Audio? get audio => _audio;

  /// Updates the active track and its derived state (metadata, shuffle/loop
  /// defaults, media controls) without starting transport playback.
  ///
  /// Kept separate from [_play] so callers can restore state on startup or
  /// clear the track on [stop] without auto-playing.
  Future<void> _setAudio(Audio? value) async {
    if (value == _audio) return;
    if (_color != null && value?.audioType != AudioType.local) {
      _setColor(null);
    }
    if (value?.audioType != _audio?.audioType) {
      final oldShuffle = _shuffle;
      _shuffle = false;
      _oldQueue = const Queue.empty();
      if (oldShuffle != _shuffle) {
        _changesController.add(const ShuffleChange(false));
      }
      final oldMode = _playlistMode;
      if (value?.isRadio ?? false) {
        // NOTE: this is when the radio stream might stop/stutter/end, so it should start again immediately
        _playlistMode = PlaylistMode.loop;
      } else {
        _playlistMode = PlaylistMode.none;
      }
      if (oldMode != _playlistMode) {
        _changesController.add(PlaylistModeChange(_playlistMode));
      }
      await setRate(1);
    }
    _audio = value;
    if (_icyMetaData != null) {
      _icyMetaData = null;
      _changesController.add(const MetadataChange(null));
    }
    _changesController.add(AudioChange(_audio));
    await _setLocalColor(_audio);
  }

  IcyMetaData? _icyMetaData;
  IcyMetaData? get icyMetaData => _icyMetaData;

  final Map<String, IcyMetaData> _icyMetaDataHistory = {};
  Map<String, IcyMetaData> get icyMetaDataHistory =>
      Map.unmodifiable(_icyMetaDataHistory);

  void removeIcyMetaDataHistory(String icyTitle) {
    _icyMetaDataHistory.remove(icyTitle);
  }

  Future<void> digestIcyMetaData(IcyMetaData value) async {
    final parsedIcyTitle = value.icyTitle.unEscapeHtml?.trim();
    if (parsedIcyTitle == null ||
        parsedIcyTitle.isEmpty ||
        parsedIcyTitle == _icyMetaData?.icyTitle) {
      return;
    }

    final cleaned = value.copyWith(icyTitle: parsedIcyTitle);
    final blocked =
        _settingsService.getStringList(SPKeys.blockedIcyTitles) ?? const [];
    if (!cleaned.isValid(blockedTitles: blocked)) {
      return;
    }

    final finalData = cleaned.copyWith(
      icyName: _audio?.title?.trim() ?? cleaned.icyName,
    );
    _icyMetaData = finalData;
    _icyMetaDataHistory.putIfAbsent(finalData.icyTitle, () => finalData);
    if (!_changesController.isClosed) {
      _changesController.add(MetadataChange(finalData));
    }

    await _processParsedIcyTitle(finalData.icyTitle);
  }

  Future<void> _processParsedIcyTitle(String parsedIcyTitle) async {
    final songInfo = parsedIcyTitle.splitByDash;
    final songTitle = songInfo.songName ?? songInfo.artist ?? parsedIcyTitle;
    final artist = songInfo.songName != null ? songInfo.artist : null;

    final baseAudio = _audio ?? const Audio(audioType: AudioType.radio);
    var mergedAudio = baseAudio.copyWith(title: songTitle, artist: artist);
    await setMediaControlsMetaData(audio: mergedAudio);

    final isDataSafeMode =
        _settingsService.getBool(SPKeys.dataSafeMode) ?? false;
    String? albumArt;
    if (!isDataSafeMode) {
      albumArt = await _onlineArtService.fetchAlbumArt(
        icyTitle: parsedIcyTitle,
      );
    }

    if (_audio?.audioType != AudioType.radio) return;

    if (albumArt != null) {
      mergedAudio = mergedAudio.copyWith(imageUrl: albumArt);
      await setMediaControlsMetaData(audio: mergedAudio);
    }

    final resolvedImageUrl =
        albumArt ?? _audio?.imageUrl ?? _audio?.albumArtUrl;
    setRemoteImageUrl(resolvedImageUrl);

    await _exposeService.exposeTitleOnline(
      title: songInfo.songName ?? '',
      artist: songInfo.artist ?? '',
      additionalInfo: _audio?.title ?? 'Internet Radio',
      imageUrl: albumArt,
    );
  }

  bool _isVideo = false;
  bool get isVideo => _isVideo;
  void _setIsVideo(bool value) {
    if (value == _isVideo) return;
    Logger.i('Loaded a video: $value', tag: '$PlayerService');
    _isVideo = value;
    _changesController.add(IsVideoChange(_isVideo));
  }

  Audio? _nextAudio;
  Audio? get nextAudio => _nextAudio;
  set nextAudio(Audio? value) {
    if (value == _nextAudio) return;
    _nextAudio = value;
    _changesController.add(NextAudioChange(_nextAudio));
  }

  bool _isPlaying = false;
  bool get isPlaying => _isPlaying;
  void setIsPlaying(bool value) {
    if (value) {
      _errorDebounceTimer?.cancel();
      _errorDebounceTimer = null;
    }
    if (value == _isPlaying) return;
    _isPlaying = value;
    _changesController.add(IsPlayingChange(_isPlaying));
    _setMediaControlsIsPlaying(value);
  }

  Duration? _duration;
  Duration? get duration => _duration;
  void setDuration(Duration? value) {
    if (value?.inSeconds == _duration?.inSeconds) return;
    _duration = value;
    _changesController.add(DurationChange(_duration));
    _setMediaControlDuration(value);
  }

  Duration? _position = Duration.zero;
  Duration? get position => _position;
  void setPosition(Duration? value) {
    if (position?.inSeconds == value?.inSeconds) return;
    _position = value;
    _changesController.add(PositionChange(_position));
    _setMediaControlPosition(value);
  }

  Duration? _buffer = Duration.zero;
  Duration? get buffer => _buffer;
  void setBuffer(Duration? value) {
    if (buffer?.inSeconds == value?.inSeconds) return;
    _buffer = value;
    _changesController.add(BufferChange(_buffer));
  }

  PlaylistMode _playlistMode = PlaylistMode.none;
  PlaylistMode get playlistMode => _playlistMode;
  void setPlaylistMode() {
    _playlistMode = switch (_playlistMode) {
      PlaylistMode.none => PlaylistMode.loop,
      PlaylistMode.loop => PlaylistMode.single,
      PlaylistMode.single => PlaylistMode.none,
    };
    _estimateNext();
    _changesController.add(PlaylistModeChange(_playlistMode));
  }

  bool _shuffle = false;
  bool get shuffle => _shuffle;
  Future<void> setShuffle(bool value) async {
    if (value == _shuffle) return;
    _shuffle = value;
    if (value) {
      _oldQueue = _queue;
      final queue = Queue(
        name: _queue.name,
        audios: List.from(_queue.audios)..shuffle(),
      );
      setQueue(queue);
    } else {
      if (_oldQueue != null &&
          _oldQueue?.name != null &&
          _oldQueue!.name == _queue.name &&
          _oldQueue!.audios.isNotEmpty) {
        setQueue(_oldQueue!);
      }
      _oldQueue = const Queue.empty();
    }
    await _estimateNext();
    _changesController.add(ShuffleChange(_shuffle));
  }

  Future<void> _handleTrackCompleted() async {
    if (_playlistMode == PlaylistMode.single) {
      await _setAudio(_audio);
      await _play();
    } else if (_playlistMode == PlaylistMode.loop ||
        _audio != null &&
            queue.audios.contains(_audio) &&
            queue.audios.indexOf(_audio!) < queue.audios.length - 1) {
      await playNext();
    }
  }

  double? _localVolumeBeforeCast;

  Future<void> connectCastDevice(CastDevice device) async {
    final wasPlaying = _isPlaying;
    final currentPos = _position;
    _localVolumeBeforeCast ??= _volume;
    await _localBackend.stop();
    await _castBackend.connect(device);
    await _bindBackend(_castBackend);
    if (_audio != null && wasPlaying) {
      await _play(newPosition: currentPos);
    }
  }

  Future<void> disconnectCastDevice({bool resumeLocally = false}) async {
    final wasPlaying = _isPlaying;
    final currentPos = _position;
    await _castBackend.disconnect(stopRenderer: true);
    await _bindBackend(_localBackend);
    final restoredVolume = _localVolumeBeforeCast ?? _volume ?? 100.0;
    _localVolumeBeforeCast = null;
    _volume = restoredVolume;
    await _localBackend.setVolume(restoredVolume);
    _changesController.add(VolumeChange(_volume));
    _firstPlay = true;
    if (resumeLocally && _audio != null && wasPlaying) {
      final resumePos = (currentPos != null && currentPos > Duration.zero)
          ? currentPos
          : null;
      unawaited(_play(newPosition: resumePos));
    } else {
      setIsPlaying(false);
    }
  }

  double? _volume = 100.0;
  double? get volume => _volume;
  Future<void> setVolume(double value) async {
    if (value == _volume) return;
    _volume = value;
    await _backend.setVolume(value);
  }

  double _rate = 1.0;
  double get rate => _rate;
  Future<void> setRate(double value) async {
    if (value == _rate) return;
    await _backend.setRate(value);
  }

  final _messageController = StreamController<String>.broadcast();
  Stream<String> get messageStream => _messageController.stream.map((e) => e);

  bool _firstPlay = true;

  /// Starts playback of the currently selected [_audio] on the active
  /// [_backend] (optionally seeking to [newPosition]).
  ///
  /// Private to avoid bypassing queue management; external callers should use
  /// [play]. Kept separate from [_setAudio] so initial resume after startup
  /// and cast backend switches can start transport without resetting track
  /// state.
  Future<void> _play({Duration? newPosition}) async {
    try {
      if (_audio == null) return;

      if (_audio!.url != null && _audio!.isPodcast) {
        _audio = audio?.copyWith(path: _podcastService.getDownloadPath(_audio));
      }

      await _backend.open(
        _audio!.toPlaybackSource(),
        startPosition: newPosition,
        volume: _volume,
      );
      setRemoteImageUrl(_audio?.imageUrl ?? _audio?.albumArtUrl);

      if (_audio != null) {
        await setMediaControlsMetaData(audio: _audio!);
      }
      await _exposeService.exposeTitleOnline(
        title: _audio?.title ?? '',
        artist: _audio?.artist ?? _audio?.copyright ?? _audio?.language ?? '',
        additionalInfo: _audio?.album ?? _audio?.podcastTitle ?? '',
        imageUrl: _audio?.imageUrl ?? _audio?.albumArtUrl,
      );
      _firstPlay = false;
    } on Exception catch (e, s) {
      _messageController.addError(e);
      Logger.e(e, trace: s, tag: '$PlayerService');
      rethrow;
    }
  }

  Future<void> playOrPause() async {
    // Allow resuming from OS media controls (e.g. Android Media Resumption)
    // after stop() cleared in-memory audio and unbound backend streams.
    if (_audio == null) {
      await init();
      if (_audio == null) return;
    } else if (_isPlayingSub == null) {
      await _bindBackend(_backend);
    }
    return _firstPlay ? _play(newPosition: _position) : _backend.playOrPause();
  }

  Future<void> pause() => _backend.pause();

  Timer? _timer;
  Timer? get timer => _timer;
  void setPauseTimer(Duration? duration, {required String message}) {
    _timer?.cancel();
    if (duration == null) {
      if (_timer != null) {
        _timer = null;
        _messageController.add(message);
      }
    } else {
      _timer = Timer(duration, () async {
        await pause();
        _timer = null;
        _changesController.add(const TimerChange(false));
        _messageController.add(message);
      });
    }
    _changesController.add(TimerChange(_timer != null));
  }

  Future<void> seek(Duration position) => _backend.seek(position);

  Future<void> resume() async {
    if (audio == null) return;
    await playOrPause();
  }

  Future<void> playNext() async {
    await safeCurrentAudioPosition();
    if (nextAudio != null) {
      await _setAudio(nextAudio!);
      await _estimateNext();
    }
    await _play();
  }

  Future<void> insertIntoQueue(List<Audio> newAudios) async {
    for (var audio in newAudios.reversed) {
      await _insertAudioIntoQueue(audio);
    }
  }

  Future<void> _insertAudioIntoQueue(Audio newAudio) async {
    if (_queue.audios.isEmpty) {
      await play(audios: [newAudio], listName: newAudio.toString());
    } else if (_audio != null) {
      final currentIndex = queue.audios.indexOf(_audio!);
      if (_queue.audios.contains(newAudio)) {
        final indexOfTitleInQueue = _queue.audios.indexOf(newAudio);
        await moveAudioInQueue(indexOfTitleInQueue, currentIndex + 1);
      } else {
        _queue.audios.insert(currentIndex + 1, newAudio);
        nextAudio = newAudio;
      }
    }
  }

  Future<void> moveAudioInQueue(int oldIndex, int newIndex) async {
    if (_queue.audios.isNotEmpty && newIndex < _queue.audios.length) {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }

      final audio = _queue.audios.removeAt(oldIndex);
      _queue.audios.insert(newIndex, audio);

      await _estimateNext();

      _changesController.add(QueueChange(_queue));
    }
  }

  Future<void> remove(Audio deleteMe) async {
    _queue.audios.remove(deleteMe);
    if (_oldQueue != null && _oldQueue!.audios.isNotEmpty) {
      _oldQueue!.audios.remove(deleteMe);
    }
    await _estimateNext();
    _changesController.add(QueueChange(_queue));
  }

  Future<void> _estimateNext() async {
    if (audio == null ||
        queue.audios.isEmpty ||
        !queue.audios.contains(audio)) {
      nextAudio = null;
      return;
    }

    final currentIndex = queue.audios.indexOf(audio!);

    if (currentIndex == queue.audios.length - 1) {
      nextAudio = queue.audios.elementAt(0);
    } else {
      nextAudio = queue.audios.elementAt(currentIndex + 1);
    }
  }

  Future<void> playPrevious() async {
    if (queue.audios.isNotEmpty == true &&
        audio != null &&
        queue.audios.contains(audio)) {
      if (position != null && position!.inSeconds > 10) {
        await seek(Duration.zero);
      } else {
        final currentIndex = queue.audios.indexOf(audio!);
        if (currentIndex == 0) {
          return;
        }
        final mightBePrevious = queue.audios.elementAtOrNull(currentIndex - 1);
        if (mightBePrevious == null) return;
        await _setAudio(mightBePrevious);
        await _estimateNext();
        await _play();
      }
    }
  }

  Future<void> play({
    required List<Audio> audios,
    required String listName,
    int? index,
  }) async {
    if (audios.isEmpty) return;

    // Re-bind backend directly instead of init() so stop()'s _firstPlay=true
    // does not briefly reload the previously stopped track before playing the new one.
    if (_isPlayingSub == null) {
      await _bindBackend(_backend);
    }

    if (audios.length == _queue.audios.length &&
        listName == _queue.name &&
        index != null &&
        audios.elementAtOrNull(index) != null) {
      await _setAudio(audios.elementAtOrNull(index)!);
    } else {
      await setShuffle(false);
      _oldQueue = const Queue.empty();
      setQueue(Queue(name: listName, audios: audios.toList()));
      await _setAudio(
        (index != null && audios.elementAtOrNull(index) != null)
            ? audios.elementAtOrNull(index)!
            : audios.first,
      );
    }
    _position = getLastPosition(_audio?.url);
    await _estimateNext();

    await _play(newPosition: _position);
  }

  String? _remoteImageUrl;
  String? get remoteImageUrl => _remoteImageUrl;
  void setRemoteImageUrl(String? url) {
    if (url == _remoteImageUrl) return;
    _setColor(null);

    _remoteImageUrl = url;

    _changesController.add(ColorChange(_color));
  }

  ImageProvider? _lastRemoteColorProvider;
  Future<void> setRemoteColorFromImageProvider(ImageProvider provider) async {
    final key = provider is ResizeImage ? provider.imageProvider : provider;
    if (key == _lastRemoteColorProvider) return;
    _lastRemoteColorProvider = key;
    try {
      final colorScheme = await ColorScheme.fromImageProvider(
        provider: provider,
      );
      if (_lastRemoteColorProvider == key) {
        _setColor(colorScheme.primary.scale(saturation: 1));
      }
    } on TimeoutException catch (e) {
      if (_lastRemoteColorProvider == key) {
        _lastRemoteColorProvider = null;
      }
      Logger.w(
        'Timed out extracting remote cover color: $e',
        tag: '$PlayerService',
      );
    } on Exception catch (e, s) {
      if (_lastRemoteColorProvider == key) {
        _lastRemoteColorProvider = null;
      }
      Logger.e(e, trace: s, tag: '$PlayerService');
    }
  }

  Color? _color;
  Color? get color => _color;
  void _setColor(Color? value) {
    if (value == null) {
      _lastRemoteColorProvider = null;
    }
    if (value == _color) return;
    _color = value;
    _changesController.add(ColorChange(_color));
  }

  Future<void> _setLocalColor(Audio? audio) async {
    try {
      if (audio == null) {
        _setColor(null);
        return;
      }
      if (audio.canHaveLocalCover) {
        final maybeData = await _localCoverService.getCover(
          albumId: audio.albumDbId!,
        );

        if (maybeData != null) {
          final colorScheme = await ColorScheme.fromImageProvider(
            provider: MemoryImage(maybeData),
          );
          _setColor(colorScheme.primary);
        }
      }
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$PlayerService');
    }
  }

  //
  // Last Positions used when the app re-opens and for podcasts
  //

  Map<String, Duration> _lastPositions = {};
  Map<String, Duration> get lastPositions => _lastPositions;
  Future<void> addLastPosition(String key, Duration lastPosition) async {
    try {
      await _dao.addLastPosition(key, lastPosition);
      _lastPositions[key] = lastPosition;
      _changesController.add(LastPositionsChange(_lastPositions));
    } on Exception catch (e, st) {
      Logger.e(e, trace: st, tag: '$PlayerService');
      _messageController.addError('Error while saving last position for $key');
    }
  }

  Future<void> _loadLastPositions() async {
    try {
      _lastPositions = await _dao.getLastPositions();
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$PlayerService');
      _messageController.addError('Error while loading last positions.');
      _lastPositions = {};
    }
  }

  Future<void> toggleAudiosProgress(
    List<Audio> audios, {
    bool markComplete = true,
  }) async {
    if (!markComplete) {
      await _dao.deleteLastPositions(audios);
      for (final e in audios) {
        if (e.url != null) {
          _lastPositions.remove(e.url!);
        }
      }
      _changesController.add(LastPositionsChange(_lastPositions));
      return;
    }

    final valid = audios
        .where((e) => e.url != null && e.durationMs != null)
        .toList();
    if (valid.isEmpty) return;

    await _dao.addLastPositions(valid);
    for (final e in valid) {
      _lastPositions[e.url!] = Duration(milliseconds: e.durationMs!.toInt());
    }
    _changesController.add(LastPositionsChange(_lastPositions));
  }

  Future<void> clearAllLastPositions() async {
    await _dao.resetAllLastPositions();
    _lastPositions.clear();
    _changesController.add(LastPositionsChange(_lastPositions));
  }

  Duration? getLastPosition(String? url) => _lastPositions[url];

  Future<void> safeCurrentAudioPosition() async {
    if (_audio?.audioType != AudioType.podcast ||
        _audio?.url == null ||
        _position == null) {
      return;
    }
    Logger.i(
      'Saving last position for ${_audio!.url}: $_position',
      tag: '$PlayerService',
    );
    await addLastPosition(_audio!.url!, _position!);
  }

  //
  // Native media trays
  //

  Future<void>? Function({
    required bool isPlaying,
    required AudioType? audioType,
    required bool queueNotEmpty,
  })?
  _onSetMediaControlsIsPlaying;
  void Function({required Audio audio, required Uri? artUri})?
  _onSetMediaControlsMetaData;
  void Function(Duration? position)? _onSetMediaControlsPosition;
  void Function(Duration? duration)? _onSetMediaControlsDuration;
  Future<void> Function()? _onStopMediaControls;

  void registerMediaControlsCallBacks({
    required Future<void> onIsPlaying({
      required bool isPlaying,
      required AudioType? audioType,
      required bool queueNotEmpty,
    }),
    required void onSetMetaData({required Audio audio, required Uri? artUri}),
    required void onSetPosition(Duration? position),
    required void onSetDuration(Duration? duration)?,
    required Future<void> Function()? onStop,
  }) {
    _onSetMediaControlsIsPlaying = onIsPlaying;
    _onSetMediaControlsMetaData = onSetMetaData;
    _onSetMediaControlsPosition = onSetPosition;
    _onSetMediaControlsDuration = onSetDuration;
    _onStopMediaControls = onStop;
  }

  void _setMediaControlsIsPlaying(bool playing) =>
      _onSetMediaControlsIsPlaying?.call(
        isPlaying: playing,
        audioType: _audio?.audioType,
        queueNotEmpty: _queue.audios.isNotEmpty,
      );

  void _setMediaControlPosition(Duration? position) =>
      _onSetMediaControlsPosition?.call(position);

  void _setMediaControlDuration(Duration? duration) =>
      _onSetMediaControlsDuration?.call(duration);

  Future<void> _setMediaControlsStop() async => _onStopMediaControls?.call();

  Future<void> setMediaControlsMetaData({required Audio audio}) async {
    final artUri = await _localCoverService.createMediaControlsArtUri(
      audio: audio,
    );
    if (_audio != audio) return;
    _onSetMediaControlsMetaData?.call(audio: audio, artUri: artUri);
  }

  Future<void> persistPlayerState() async {
    await _writePlayerState();
    await safeCurrentAudioPosition();
  }

  Future<void> _loadPlayerState() async {
    try {
      final state = await _dao.getPlayerState();

      if (state.volume != null) {
        final savedVolume = double.tryParse(state.volume!);
        if (savedVolume != null) {
          _volume = savedVolume;
          await setVolume(savedVolume);
        }
      }

      if (state.rate != null) {
        await setRate(double.tryParse(state.rate!) ?? 1.0);
      }

      Audio? audio;
      if (state.audioJson != null) {
        audio = Audio.fromMap(json.decode(state.audioJson!));
      }
      if (audio == null) return;

      await _setAudio(audio);
      setRemoteImageUrl(audio.imageUrl);

      if (state.duration != null) {
        setDuration(state.duration!.parsedDuration);
      }
      if (state.position != null) {
        setPosition(state.position!.parsedDuration);
      }

      await _estimateNext();

      await setMediaControlsMetaData(audio: audio);
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$PlayerService');
    }
  }

  Future<void> _writePlayerState() async {
    try {
      final audioJson = _audio != null ? json.encode(_audio!.toMap()) : null;

      await _dao.setPlayerState(
        audioJson: audioJson,
        duration: _duration?.toString(),
        position: _position?.toString(),
        volume: _volume?.toString(),
        rate: _rate.toString(),
      );
      Logger.i(
        'Player state saved, audio: ${_audio?.title}, position: $_position, volume: $_volume, rate: $_rate,',
        tag: '$PlayerService',
      );
    } on Exception catch (e, st) {
      Logger.e(e, trace: st, tag: '$PlayerService');
    }
  }

  Future<void> _wipePlayerState() async {
    try {
      await _dao.deletePlayerState();
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$PlayerService');
      _messageController.addError('Error while wiping player state.');
    }
  }

  Future<void> resetPlayerState() async {
    await _wipePlayerState();
    await stop();
  }

  void playPath([String? path]) {
    if (path == null) {
      return;
    }
    try {
      final file = File(path);

      if (file.existsSync() && file.isPlayable) {
        play(listName: path, audios: [Audio.local(file, getImage: true)]);
      }
    } on Exception catch (e, s) {
      Logger.e(e, trace: s, tag: '$PlayerService');
    }
  }

  Future<void> stop() async {
    // Only persist while an audio is loaded so repeated stop() calls do not
    // overwrite the last played track needed for OS media-tray resume.
    if (_audio != null) {
      await persistPlayerState();
    }
    await _setAudio(null);

    await _exposeService.exposeTitleOnline(
      title: '',
      artist: '',
      additionalInfo: '',
      imageUrl: null,
    );

    _nextAudio = null;
    _queue = const Queue.empty();
    _oldQueue = const Queue.empty();
    _changesController.add(QueueChange(_queue));
    _position = Duration.zero;
    _changesController.add(PositionChange(_position));
    _duration = null;
    _changesController.add(const DurationChange(null));
    _buffer = null;
    _changesController.add(const BufferChange(null));
    _isPlaying = false;
    _changesController.add(const IsPlayingChange(false));
    if (_playlistMode != PlaylistMode.none) {
      _playlistMode = PlaylistMode.none;
      _changesController.add(const PlaylistModeChange(PlaylistMode.none));
    }
    if (_shuffle) {
      _shuffle = false;
      _changesController.add(const ShuffleChange(false));
    }
    setRemoteImageUrl(null);
    _setColor(null);
    // Mark for reload so a subsequent playOrPause() (e.g. from Android tray)
    // restores the persisted track and re-opens the backend.
    _firstPlay = true;
    await dispose(disposePlayer: false);
    await _backend.stop();
    _changesController.add(const ResetChange());
    await _setMediaControlsStop();
  }

  Future<void> shutdown() async {
    try {
      await _setMediaControlsStop();
    } catch (e, s) {
      Logger.e(e, trace: s, tag: '$PlayerService');
    }

    try {
      await persistPlayerState();
    } catch (e, s) {
      Logger.e(e, trace: s, tag: '$PlayerService');
    }

    try {
      unawaited(
        _exposeService.exposeTitleOnline(
          title: '',
          artist: '',
          additionalInfo: '',
          imageUrl: null,
        ),
      );
    } catch (_) {}

    try {
      if (_castBackend.isCasting) {
        await _castBackend.disconnect(stopRenderer: true);
      }
      await _localBackend.stop();
    } catch (e, s) {
      Logger.e(e, trace: s, tag: '$PlayerService');
    }

    try {
      unawaited(dispose(disposePlayer: true));
    } catch (e, s) {
      Logger.e(e, trace: s, tag: '$PlayerService');
    }
  }
}
