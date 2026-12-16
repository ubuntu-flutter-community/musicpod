import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../dependencies.dart';

part 'app_init_manager.g.dart';

@Riverpod(keepAlive: true)
class AppInitManager extends _$AppInitManager {
  @override
  Future<void> build() => configureDependencies();

  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(configureDependencies);
  }
}
