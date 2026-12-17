import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../common/util/action_gate.dart';
import '../dependencies.dart';

part 'app_init_manager.g.dart';

@Riverpod(keepAlive: true)
class AppInitManager extends _$AppInitManager with AsyncActions<void> {
  @override
  Future<void> build() => configureDependencies();

  Future<void> retry() => runAction(
    configureDependencies,
    mode: ActionMode.drop,
    dropWhileBuilding: true,
  );
}
