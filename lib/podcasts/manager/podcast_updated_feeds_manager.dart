import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/util/action_gate.dart';
import '../../dependencies.dart';
import '../service/podcast_service.dart';

part 'podcast_updated_feeds_manager.g.dart';

@Riverpod(keepAlive: true)
class PodcastUpdatedFeedsManager extends _$PodcastUpdatedFeedsManager
    with AsyncActions<Set<String>> {
  late final PodcastService _podcastService = di<PodcastService>();

  @override
  Future<Set<String>> build() => _podcastService.getPodcastUpdates();

  Future<void> refresh() => runAction(
    _podcastService.getPodcastUpdates,
    mode: ActionMode.drop,
    dropWhileBuilding: true,
  );

  void updateFeeds(Set<String> feedUrls) {
    state = AsyncData(feedUrls);
  }
}
