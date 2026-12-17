import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/util/action_gate.dart';
import '../../dependencies.dart';
import '../data/podcast_toggle_capsule.dart';
import '../service/podcast_service.dart';
import 'episodes_manager.dart';
import 'podcast_genre_manager.dart';
import 'podcast_short_info_manager.dart';

part 'subscribed_podcasts_manager.g.dart';

@Riverpod(keepAlive: true)
class SubscribedPodcastsManager extends _$SubscribedPodcastsManager
    with AsyncActions<Set<String>> {
  @override
  Future<Set<String>> build() => di<PodcastService>().getSubscribedPodcasts();

  Future<void> togglePodcastSubscription({
    required String feedUrl,
    String? imageUrl,
    String? name,
    String? artist,
  }) async {
    await di<PodcastService>().togglePodcastSubscription(feedUrl: feedUrl);
    ref.invalidate(episodesManagerProvider(feedUrl));
    ref.invalidate(podcastShortInfoManagerProvider(feedUrl));
    ref.invalidate(podcastGenreManagerProvider(feedUrl));
    state = AsyncData(await di<PodcastService>().getSubscribedPodcasts());
  }

  Future<void> toggleSubscription(PodcastToggleCapsule param) =>
      togglePodcastSubscription(
        feedUrl: param.feedUrl,
        imageUrl: param.imageUrl,
        name: param.name,
        artist: param.artist,
      );

  Future<void> refresh() => runAction(
    di<PodcastService>().getSubscribedPodcasts,
    mode: ActionMode.drop,
    dropWhileBuilding: true,
  );
}
