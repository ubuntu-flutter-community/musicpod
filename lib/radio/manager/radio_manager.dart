import 'dart:async';

import 'package:radio_browser_api/src/models/tag.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/data/audio.dart';
import '../../common/util/action_gate.dart';
import '../../dependencies.dart';
import '../service/radio_service.dart';

part 'radio_manager.g.dart';

@Riverpod(keepAlive: true)
class RadioManager extends _$RadioManager with AsyncActions<String?> {
  late final RadioService _radioService = di<RadioService>();

  @override
  Future<String?> build() => _radioService.connectToServer();

  Future<void> reconnect() => runAction(
    _radioService.connectToServer,
    mode: ActionMode.drop,
    dropWhileBuilding: true,
  );

  Future<List<Audio>?> search({
    String? country,
    String? name,
    String? state,
    String? tag,
    String? language,
    required int limit,
  }) async {
    await future;
    return _radioService.search(
      country: country,
      name: name,
      state: state,
      tag: tag,
      language: language,
      limit: limit,
    );
  }

  Future<Audio?> getAudioByUUID(String uuid) async {
    final fromDb = await _radioService.getAudioByUUID(uuid, fromDBOnly: true);
    if (fromDb != null) {
      return fromDb;
    }
    await future;
    return _radioService.getAudioByUUID(uuid, fromDBOnly: false);
  }

  Future<Audio?> getStationByUrl(String url) async {
    await future;
    return _radioService.getAudioByUrl(url);
  }

  Future<List<Tag>> loadTags() async {
    await future;
    return _radioService.loadTags();
  }

  Future<Audio?> findSimilarStation(Audio audio) async {
    await future;
    return _radioService.findSimilarStation(audio);
  }

  Future<String?> getStationNameByUUID(String uuid) =>
      _radioService.getStationNameByUUID(uuid);

  Future<String?> getStationImageByUUID(String uuid) =>
      _radioService.getStationImageByUUID(uuid);
}

@riverpod
class SimilarStationManager extends _$SimilarStationManager
    with AsyncActions<Audio?> {
  @override
  FutureOr<Audio?> build() => null;

  Future<Audio?> findSimilarStation(Audio audio) async {
    final result = await runAction(() async {
      await ref.watch(radioManagerProvider.future);
      return ref.watch(radioManagerProvider.notifier).findSimilarStation(audio);
    }, mode: ActionMode.restart);
    return result.valueOrNull;
  }
}
