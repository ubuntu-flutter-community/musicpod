import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../app/page_ids.dart';
import '../../common/data/audio.dart';
import '../../common/util/action_gate.dart';
import '../../dependencies.dart';
import '../../extensions/ref_x.dart';
import '../data/playlist_action.dart';
import '../service/local_audio_service.dart';
import 'liked_audio_paths_manager.dart';
import 'local_audio_manager.dart';

part 'liked_audios_manager.g.dart';

@riverpod
class LikedAudiosManager extends _$LikedAudiosManager
    with AsyncActions<List<Audio>?> {
  late final LocalAudioService _service = di<LocalAudioService>();

  @override
  Future<List<Audio>?> build() async {
    ref.cacheFor(const Duration(minutes: 5));
    await ref.watch(localAudioManagerProvider.future);
    return _service.findLikedAudios();
  }

  Future<void> createOrChangeLikedAudios(PlaylistChange param) =>
      runAction(() async {
        await _service.createOrChangeLikedAudios(param);
        ref.invalidate(likedAudioPathsManagerProvider);
        return _service.findLikedAudios();
      }, mode: ActionMode.queue);

  Future<void> addLikedAudios(List<Audio> audios) async =>
      createOrChangeLikedAudios(
        PlaylistChange(
          id: PageIDs.likedAudios,
          action: PlaylistAction.addTo,
          audios: audios,
        ),
      );

  Future<void> removeLikedAudios(List<Audio> audios) async =>
      createOrChangeLikedAudios(
        PlaylistChange(
          id: PageIDs.likedAudios,
          action: PlaylistAction.removeFrom,
          audios: audios,
        ),
      );
}
