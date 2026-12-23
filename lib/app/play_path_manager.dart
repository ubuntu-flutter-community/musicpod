import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../common/util/action_gate.dart';
import '../dependencies.dart';
import '../player/service/player_service.dart';
import 'app_init_manager.dart';

part 'play_path_manager.g.dart';

@riverpod
class PlayPathManager extends _$PlayPathManager with AsyncActions<String?> {
  @override
  FutureOr<String?> build() => null;

  Future<void> playPath(String? path) => runAction(() async {
    if (path == null || path.isEmpty) return null;
    await ref.read(appInitManagerProvider.future);
    di<PlayerService>().playPath(path);
    return path;
  }, mode: ActionMode.restart);
}
