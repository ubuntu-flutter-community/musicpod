import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/util/action_gate.dart';
import '../../dependencies.dart';
import '../service/local_audio_service.dart';
import 'local_audio_manager.dart';

part 'tracks_synced_manager.g.dart';

@Riverpod(keepAlive: true)
class TracksSyncedManager extends _$TracksSyncedManager
    with AsyncActions<bool> {
  late final LocalAudioService _service = di<LocalAudioService>();

  @override
  Future<bool> build() async {
    await ref.watch(localAudioManagerProvider.future);
    return _service.areTracksSynced();
  }

  Future<bool> checkTracksSynced() async {
    final result = await runAction(
      _service.areTracksSynced,
      mode: ActionMode.drop,
      dropWhileBuilding: true,
    );
    return result.valueOrNull ?? state.value ?? true;
  }
}
