import '../../common/data/audio.dart';
import '../service/playback_backend.dart';

extension AudioPlaybackSourceX on Audio {
  PlaybackSource toPlaybackSource() => PlaybackSource(
    path: path,
    url: url,
    title: title ?? '',
    artist: artist,
    album: album ?? podcastTitle,
    artUri: imageUrl ?? albumArtUrl,
    codec: codec,
    localCoverAlbumDbId: canHaveLocalCover ? albumDbId : null,
    localCoverMimeType: pictureMimeType,
    duration: durationMs != null
        ? Duration(milliseconds: durationMs!.round())
        : Duration.zero,
    isLiveStream: isRadio,
    preferProxy: isPodcast || isRadio,
  );
}
