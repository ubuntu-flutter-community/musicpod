import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../dependencies.dart';
import '../data/icy_meta_data.dart';
import '../data/player_change.dart';
import '../service/player_service.dart';

part 'icy_metadata_manager.g.dart';

@Riverpod(keepAlive: true)
class IcyMetadataManager extends _$IcyMetadataManager {
  PlayerService get _playerService => di<PlayerService>();

  StreamSubscription<MetadataChange>? _sub;

  @override
  IcyMetaData? build() {
    _sub?.cancel();

    _sub = _playerService.changes.whereType<MetadataChange>().listen((change) {
      state = change.metadata;
    });

    ref.onDispose(() => _sub?.cancel());

    return _playerService.icyMetaData;
  }
}
