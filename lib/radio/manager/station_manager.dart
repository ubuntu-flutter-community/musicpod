import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/data/audio.dart';
import '../../dependencies.dart';
import '../service/radio_service.dart';
import 'radio_manager.dart';

part 'station_manager.g.dart';

@riverpod
class StationManager extends _$StationManager {
  @override
  Future<Audio?> build(String uuid) async {
    final radioService = di<RadioService>();
    final fromDb = await radioService.getAudioByUUID(uuid, fromDBOnly: true);
    if (fromDb != null) {
      return fromDb;
    }
    await ref.watch(radioManagerProvider.future);
    return radioService.getAudioByUUID(uuid, fromDBOnly: false);
  }
}

@riverpod
class StationNameManager extends _$StationNameManager {
  @override
  Future<String?> build(String uuid) =>
      di<RadioService>().getStationNameByUUID(uuid);
}

@riverpod
class StationImageManager extends _$StationImageManager {
  @override
  Future<String?> build(String uuid) =>
      di<RadioService>().getStationImageByUUID(uuid);
}
