import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/util/action_gate.dart';
import '../../dependencies.dart';
import '../service/podcast_service.dart';
import 'episodes_manager.dart';
import 'podcast_genre_manager.dart';
import 'podcast_short_info_manager.dart';

part 'podcast_clean_manager.g.dart';

@Riverpod(keepAlive: true)
class PodcastCleanManager extends _$PodcastCleanManager {
  late final PodcastService _podcastService = di<PodcastService>();
  final _gate = ActionGate();

  @override
  AsyncValue<Set<String>?> build() => const AsyncData(null);

  Future<Set<String>> clean({bool reclaimDiskSpace = false}) async {
    final result = await _gate.run<Set<String>>(
      () async {
        if (!ref.mounted) throw const NotifierDisposedException();
        state = const AsyncLoading();
        final unsubscribedPodcasts = await _podcastService
            .deleteUnsubscribedPodcastData();

        if (unsubscribedPodcasts != null) {
          for (final feedUrl in unsubscribedPodcasts) {
            ref.invalidate(episodesManagerProvider(feedUrl));
            ref.invalidate(podcastShortInfoManagerProvider(feedUrl));
            ref.invalidate(podcastGenreManagerProvider(feedUrl));
          }
        }

        if (reclaimDiskSpace) {
          await _podcastService.reclaimDiskSpace();
        }

        return Set<String>.from(unsubscribedPodcasts ?? {});
      },
      mode: ActionMode.drop,
      onResult: (result) {
        if (!ref.mounted) return;
        switch (result) {
          case ActionCompleted(:final value):
            state = AsyncData(value);
          case ActionFailed(:final error, :final stackTrace):
            state = AsyncError(error, stackTrace);
          case ActionSkipped():
            break;
        }
      },
    );

    return result.valueOrNull ?? state.value ?? <String>{};
  }
}
