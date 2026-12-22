import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../dependencies.dart';
import '../data/icy_meta_data.dart';
import '../data/player_change.dart';
import '../service/player_service.dart';

part 'icy_metadata_history_manager.g.dart';

@Riverpod(keepAlive: true)
class IcyMetadataHistoryManager extends _$IcyMetadataHistoryManager {
  PlayerService get _playerService => di<PlayerService>();

  StreamSubscription<MetadataChange>? _sub;

  @override
  Map<String, IcyMetaData> build() {
    _sub?.cancel();

    _sub = _playerService.changes.whereType<MetadataChange>().listen((change) {
      final metadata = change.metadata;
      if (metadata != null) {
        add(icyTitle: metadata.icyTitle, icyMetaData: metadata);
      }
    });

    ref.onDispose(() => _sub?.cancel());

    return Map<String, IcyMetaData>.of(_playerService.icyMetaDataHistory);
  }

  void add({required String icyTitle, required IcyMetaData icyMetaData}) {
    if (!state.containsKey(icyTitle)) {
      state = {...state, icyTitle: icyMetaData};
    }
  }

  void remove(String icyTitle) {
    _playerService.removeIcyMetaDataHistory(icyTitle);
    if (state.containsKey(icyTitle)) {
      final newMap = {...state}..remove(icyTitle);
      state = newMap;
    }
  }

  IcyMetaData? getMetadata(String? icyTitle) =>
      icyTitle == null ? null : state[icyTitle];

  Iterable<MapEntry<String, IcyMetaData>> filteredHistory({
    required String? filter,
  }) => state.entries.where(
    (e) => filter == null
        ? true
        : e.value.icyName.contains(filter) || filter.contains(e.value.icyName),
  );

  String getHistoryList({String? filter}) => filteredHistory(
    filter: filter,
  ).map((e) => '${e.value.icyTitle}\n').toList().reversed.join();
}
