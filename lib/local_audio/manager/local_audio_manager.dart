import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/util/action_gate.dart';
import '../../dependencies.dart';
import '../data/local_audio_state.dart';
import '../service/local_audio_service.dart';

part 'local_audio_manager.g.dart';

@Riverpod(keepAlive: true)
class LocalAudioManager extends _$LocalAudioManager
    with AsyncActions<LocalAudioState> {
  late final LocalAudioService _localAudioService = di<LocalAudioService>();

  @override
  Future<LocalAudioState> build() async {
    final result = await _localAudioService.init(
      forceInit: false,
      updateProgress: (p) => state = AsyncLoading(progress: p),
    );
    return LocalAudioState(failedImports: result.failedImports);
  }

  Future<LocalAudioState> initAudios({
    bool forceInit = false,
    String? directory,
  }) async {
    final isExplicitScan = directory != null || forceInit;
    final result = await runAction(
      () async {
        final result = await _localAudioService.init(
          forceInit: forceInit,
          newDirectory: directory,
          updateProgress: (p) => state = AsyncLoading(progress: p),
        );
        return LocalAudioState(failedImports: result.failedImports);
      },
      mode: isExplicitScan ? ActionMode.queue : ActionMode.drop,
      dropWhileBuilding: !isExplicitScan,
      initialProgress: 0.0,
    );
    return result.valueOrNull ?? state.value ?? const LocalAudioState();
  }
}
