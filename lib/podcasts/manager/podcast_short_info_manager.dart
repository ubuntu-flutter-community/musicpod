import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/util/action_gate.dart';
import '../../dependencies.dart';
import '../data/podcast_short_info.dart';
import '../service/podcast_service.dart';

part 'podcast_short_info_manager.g.dart';

@riverpod
class PodcastShortInfoManager extends _$PodcastShortInfoManager
    with AsyncActions<PodcastShortInfo?> {
  @override
  Future<PodcastShortInfo?> build(String feedUrl) =>
      di<PodcastService>().getPodcastShortInfo(feedUrl);

  Future<void> reload() => runAction(
    () => di<PodcastService>().getPodcastShortInfo(feedUrl),
    mode: ActionMode.drop,
    dropWhileBuilding: true,
  );

  void setShortInfo(PodcastShortInfo info) {
    state = AsyncData(info);
  }
}
