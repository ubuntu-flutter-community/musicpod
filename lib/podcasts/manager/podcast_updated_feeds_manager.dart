import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../dependencies.dart';
import '../service/podcast_service.dart';
import 'podcast_updates_manager.dart';

part 'podcast_updated_feeds_manager.g.dart';

@Riverpod(keepAlive: true)
class PodcastUpdatedFeedsManager extends _$PodcastUpdatedFeedsManager {
  late final PodcastService _podcastService = di<PodcastService>();

  @override
  Future<Set<String>> build() async {
    final updatesState = ref.watch(podcastUpdatesManagerProvider);
    if (updatesState.lastCapsule == null) {
      return _podcastService.getPodcastUpdates();
    }
    return updatesState.updates.keys.toSet();
  }
}
