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
  static const int quickLimit = 8;
  static const int pageDefaultLimit = 32;

  @override
  Future<List<Audio>> build(String query, {int limit = quickLimit}) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    var disposed = false;
    ref.onDispose(() => disposed = true);
    if (limit == quickLimit) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (disposed) return const [];
    }

    ref.cacheFor(const Duration(minutes: 2));
    await ref.watch(radioManagerProvider.future);
    if (disposed) return const [];

    final stations = await di<RadioService>().search(
      name: trimmed,
      limit: limit,
    );
    return (stations ?? const <Audio>[]).where((s) => s.uuid != null).toList();
  }
}
