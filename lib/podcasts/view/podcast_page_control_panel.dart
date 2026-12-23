import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/adaptive_menu_button.dart';
import '../../common/view/adaptive_modal.dart';
import '../../common/view/audio_filter.dart';
import '../../common/view/audio_page_type.dart';
import '../../common/view/audio_tile_image.dart';
import '../../common/view/avatar_play_button.dart';
import '../../common/view/stream_provider_share_button.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../../player/manager/audio_progress_manager.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/manager/play_pause_manager.dart';
import '../../player/manager/queue_manager.dart';
import '../../settings/data/shared_preferences_keys.dart';
import '../../settings/manager/settings_manager.dart';
import '../data/podcast_update_capsule.dart';
import '../manager/episodes_manager.dart';
import '../manager/podcast_collection_filter_manager.dart';
import '../manager/podcast_short_info_manager.dart';
import '../manager/podcast_updates_manager.dart';
import '../manager/subscribed_podcasts_manager.dart';
import 'podcast_sub_button.dart';

class PodcastPageControlPanel extends ConsumerWidget {
  const PodcastPageControlPanel({super.key, required this.feedUrl});

  final String feedUrl;

  void _onPlayAllPressed(BuildContext context, WidgetRef ref) {
    final pageIsQueue = ref.read(queueManagerProvider).name == feedUrl;

    if (pageIsQueue) {
      ref.read(playPauseManagerProvider.notifier).playOrPause();
      return;
    }

    final episodesState = ref.read(episodesManagerProvider(feedUrl)).value;
    final allEpisodes = episodesState?.allEpisodes ?? [];
    final loadedEpisodes = episodesState?.episodes ?? [];

    if (allEpisodes.isEmpty) return;

    if (!(episodesState?.hasMore ?? false) ||
        loadedEpisodes.length >= allEpisodes.length) {
      ref
          .read(currentAudioManagerProvider.notifier)
          .play(audios: allEpisodes, listName: feedUrl);
      return;
    }

    AdaptiveModal.show(
      dialogWidth: DialogWidth.medium,
      modalLevel: ModalLevel.success,
      headerIconData: context.icons.playFilled,
      showCancel: false,
      context: context,
      title: Text(context.l10n.playAll + '?'),
      confirmLabel: context.l10n.playAllEpisodes(allEpisodes.length.toString()),
      onConfirm: () => ref
          .read(currentAudioManagerProvider.notifier)
          .play(audios: allEpisodes, listName: feedUrl),
      additionalActions: [
        OutlinedButton(
          onPressed: () {
            Navigator.of(context, rootNavigator: true).pop();
            ref
                .read(currentAudioManagerProvider.notifier)
                .play(audios: loadedEpisodes, listName: feedUrl);
          },
          child: Text(
            context.l10n.playOnlyLoadedEpisodes(
              loadedEpisodes.length.toString(),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shortInfo = ref.watch(podcastShortInfoManagerProvider(feedUrl)).value;

    final artist = shortInfo?.artist ?? '';
    final title = shortInfo?.name ?? '';

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: A.smallSpacing,
        children: [
          PodcastSubButton(
            pageId: feedUrl,
            imageUrl: shortInfo?.imageUrl,
            name: title,
            artist: artist,
          ),
          AvatarPlayButton(
            pageId: feedUrl,
            audioPageType: AudioPageType.podcast,
            onPressed: () => _onPlayAllPressed(context, ref),
          ),
          PodcastPageOptionButton(
            feedUrl: feedUrl,
            title: title,
            artist: artist,
          ),
        ],
      ),
    );
  }
}

class PodcastPageOptionButton extends ConsumerWidget {
  const PodcastPageOptionButton({
    super.key,
    required this.feedUrl,
    this.title,
    this.artist,
  });

  final String feedUrl;
  final String? title;
  final String? artist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final episodeResults = ref.watch(episodesManagerProvider(feedUrl));
    final firstEpisode = episodeResults.value?.episodes.firstOrNull;
    final l10n = context.l10n;

    return AdaptiveMenuButton(
      enabled:
          !episodeResults.isLoading &&
          !episodeResults.hasError &&
          feedUrl.isNotEmpty,
      title: Text(title ?? ''),
      subtitle: artist != null ? Text(artist!) : null,
      headerLeading: firstEpisode != null
          ? AudioTileImage(size: kAudioTrackWidth, audio: firstEpisode)
          : null,
      footer: StreamProviderRow(
        iconColor: context.colorScheme.onSurface,
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        text: title ?? '',
      ),
      actionsBuilder: (context) {
        final icons = context.icons;
        final episodesState = ref.read(episodesManagerProvider(feedUrl)).value;
        final episodes = episodesState?.episodes ?? [];
        final showSearch = episodesState?.showSearch ?? false;
        final ascending = episodesState?.order == AudioSortOrder.ascending;
        final isTogglingProgress = ref.read(
          audioProgressManagerProvider.select((s) => s.isToggling),
        );
        final hideCompletedEpisodes =
            ref.read(
              settingsBoolManagerProvider(SPKeys.hideCompletedEpisodes),
            ) ??
            false;
        final showDownloadsOnly = ref.read(podcastDownloadsOnlyManagerProvider);
        final isSubscribed =
            ref
                .read(subscribedPodcastsManagerProvider)
                .value
                ?.contains(feedUrl) ??
            false;

        return [
          AdaptiveMenuAction(
            icon: icons.search,
            label: l10n.search,
            selected: showSearch,
            onTap: () => ref
                .read(episodesManagerProvider(feedUrl).notifier)
                .toggleShowSearch(),
          ),
          AdaptiveMenuAction(
            icon: !hideCompletedEpisodes ? icons.show : icons.hide,
            label: !hideCompletedEpisodes
                ? l10n.showCompletedEpisodes
                : l10n.hideCompletedEpisodes,
            selected: hideCompletedEpisodes,
            onTap: () => ref
                .read(
                  settingsBoolManagerProvider(
                    SPKeys.hideCompletedEpisodes,
                  ).notifier,
                )
                .toggle(),
          ),
          AdaptiveMenuAction(
            icon: showDownloadsOnly ? icons.downloadFilled : icons.download,
            label: l10n.downloadsOnly,
            selected: showDownloadsOnly,
            onTap: ref
                .read(podcastDownloadsOnlyManagerProvider.notifier)
                .toggle,
          ),
          if (isSubscribed) ...[
            AdaptiveMenuAction(
              icon: ascending ? icons.ascending : icons.descending,
              label: l10n.reorder,
              selected: ascending,
              onTap: () => ref
                  .read(episodesManagerProvider(feedUrl).notifier)
                  .reorder(
                    ascending
                        ? AudioSortOrder.descending
                        : AudioSortOrder.ascending,
                  ),
            ),
            AdaptiveMenuAction(
              icon: icons.refresh,
              label: l10n.checkForUpdates,
              onTap: () => ref
                  .read(podcastUpdatesManagerProvider.notifier)
                  .run(
                    PodcastUpdateCapsule(
                      type: PodcastUpdateType.update,
                      feedUrls: [feedUrl],
                    ),
                  ),
            ),
          ],
          if (!isTogglingProgress && episodes.isNotEmpty) ...[
            AdaptiveMenuAction(
              icon: icons.markAllRead,
              label: l10n.markAllEpisodesAsDone,
              onTap: () => ref
                  .read(audioProgressManagerProvider.notifier)
                  .toggleAudiosProgress(audios: episodes, markComplete: true),
            ),
            AdaptiveMenuAction(
              icon: icons.replay,
              label: l10n.replayAllEpisodes,
              onTap: () => ref
                  .read(audioProgressManagerProvider.notifier)
                  .toggleAudiosProgress(audios: episodes, markComplete: false),
            ),
          ],
        ];
      },
    );
  }
}
