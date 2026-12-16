import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/data/audio.dart';
import '../../dependencies.dart';
import '../../extensions/ref_x.dart';
import '../../search/data/search_timeout_exception.dart';
import '../service/radio_service.dart';
import 'radio_manager.dart';

part 'radio_tag_stations_manager.g.dart';

@riverpod
class RadioTagStationsManager extends _$RadioTagStationsManager {
  static const int defaultLimit = 64;

  @override
  Future<List<Audio>> build(String tag, {int limit = defaultLimit}) async {
    ref.cacheFor(const Duration(minutes: 5));
    await ref.watch(radioManagerProvider.future);

    final stations = await di<RadioService>()
        .search(tag: tag.toLowerCase(), limit: limit)
        .timeout(
          const Duration(seconds: SearchTimeoutException.searchTimeoutSeconds),
          onTimeout: () => throw SearchTimeoutException(),
        );

    return (stations ?? const <Audio>[])
        .where((station) => station.uuid != null)
        .toList();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
