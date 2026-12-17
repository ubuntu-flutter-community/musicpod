import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/data/audio.dart';
import '../../common/util/action_gate.dart';
import '../../dependencies.dart';
import '../data/podcast_update_capsule.dart';
import '../data/podcast_updates_state.dart';
import '../service/podcast_service.dart';
import 'episodes_manager.dart';
import 'podcast_updated_feeds_manager.dart';

part 'podcast_updates_manager.g.dart';

@Riverpod(keepAlive: true)
class PodcastUpdatesManager extends _$PodcastUpdatesManager {
  late final PodcastService _podcastService = di<PodcastService>();
  final _gate = ActionGate();

  @override
  PodcastUpdatesState build() => const PodcastUpdatesState();

  Future<void> run(PodcastUpdateCapsule capsule) => _gate.run<void>(
    () async {
      state = state.copyWith(
        isRunning: true,
        progress: 0.0,
        error: null,
        lastCapsule: capsule,
      );

      if (capsule.type == PodcastUpdateType.remove) {
        await _podcastService.removePodcastUpdates(
          feedUrls: capsule.feedUrls,
          updateProgress: (p) {
            if (ref.mounted) state = state.copyWith(progress: p);
          },
        );

        ref.invalidate(podcastUpdatedFeedsManagerProvider);

        final updatedFeeds = await _podcastService.getPodcastUpdates();
        final result = <String, Set<Audio>>{
          for (final feedUrl in updatedFeeds) feedUrl: {},
        };

        if (!ref.mounted) return;
        state = state.copyWith(
          isRunning: false,
          progress: 1.0,
          updates: result,
        );
        return;
      }

      final updates = await _podcastService.checkForUpdates(
        feedUrls: capsule.feedUrls,
        updateProgress: (p) {
          if (ref.mounted) state = state.copyWith(progress: p);
        },
      );

      ref.invalidate(podcastUpdatedFeedsManagerProvider);
      for (final feedUrl in updates.keys) {
        ref.invalidate(episodesManagerProvider(feedUrl));
      }

      if (!ref.mounted) return;
      state = state.copyWith(isRunning: false, progress: 1.0, updates: updates);
    },
    mode: capsule.type == PodcastUpdateType.remove
        ? ActionMode.queue
        : ActionMode.drop,
    onResult: (result) {
      if (!ref.mounted) return;
      if (result case ActionFailed(:final error, :final stackTrace)) {
        state = state.copyWith(
          isRunning: false,
          error: error,
          stackTrace: stackTrace,
        );
      }
    },
  );

  void clear() {
    state = const PodcastUpdatesState();
  }
}
