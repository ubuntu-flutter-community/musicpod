import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/data/audio.dart';
import '../../dependencies.dart';
import '../../extensions/ref_x.dart';
import '../../radio/manager/radio_manager.dart';
import '../../radio/service/radio_service.dart';

part 'radio_quick_search_manager.g.dart';

@riverpod
class RadioQuickSearchManager extends _$RadioQuickSearchManager {
  @override
  Future<List<Audio>> build(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    var disposed = false;
    ref.onDispose(() => disposed = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (disposed) return const [];

    ref.cacheFor(const Duration(minutes: 2));
    await ref.watch(radioManagerProvider.future);
    if (disposed) return const [];

    final stations = await di<RadioService>().search(name: trimmed, limit: 8);
    return (stations ?? const <Audio>[]).where((s) => s.uuid != null).toList();
  }
}
