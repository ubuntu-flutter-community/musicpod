import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/adaptive_multi_layout_body.dart';
import '../../common/view/header_bar.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../player/manager/audio_progress_manager.dart';
import '../data/podcast_update_capsule.dart';
import '../manager/episodes_manager.dart';
import '../manager/podcast_clean_manager.dart';
import '../manager/podcast_genre_manager.dart';
import '../manager/podcast_updates_manager.dart';
import '../manager/subscribed_podcasts_manager.dart';
import 'podcast_error_page.dart';
import 'podcast_loading_page.dart';
import 'podcast_page_control_panel.dart';
import 'podcast_page_header.dart';
import 'podcast_page_search_field.dart';
import 'sliver_podcast_page_list.dart';

class PodcastPage extends ConsumerStatefulWidget {
  const PodcastPage({super.key, required this.feedUrl, this.genre});

  final String feedUrl;
  final String? genre;

  @override
  ConsumerState<PodcastPage> createState() => _PodcastPageState();
}

class _PodcastPageState extends ConsumerState<PodcastPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.genre != null) {
        ref
            .read(podcastGenreManagerProvider(widget.feedUrl).notifier)
            .updateGenre(widget.genre!);
      }

      ref
          .read(podcastUpdatesManagerProvider.notifier)
          .run(
            PodcastUpdateCapsule(
              feedUrls: [widget.feedUrl],
              type: PodcastUpdateType.remove,
            ),
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(
      audioProgressManagerProvider.select((s) => s.hasMissingDuration),
      (previous, hasMissing) {
        if (hasMissing) {
          context.toast(
            Text(context.l10n.podcastDoesNotSendEpisodeDuration),
            duration: const Duration(seconds: 5),
          );
        }
      },
    );

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          final cleanManager = ref.read(podcastCleanManagerProvider.notifier);
          Future.microtask(() => cleanManager.clean(reclaimDiskSpace: false));
        }
      },
      child: ref
          .watch(episodesManagerProvider(widget.feedUrl))
          .when(
            data: (_) => _PodcastPage(feedUrl: widget.feedUrl),
            loading: () => PodcastLoadingPage(feedUrl: widget.feedUrl),
            error: (error, stackTrace) => PodcastErrorPage(
              error: error,
              feedUrl: widget.feedUrl,
              stackTrace: stackTrace,
            ),
          ),
    );
  }
}

class _PodcastPage extends ConsumerWidget {
  const _PodcastPage({required this.feedUrl});

  final String feedUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showSearch =
        ref.watch(episodesManagerProvider(feedUrl)).value?.showSearch ?? false;

    final isSubscribed =
        ref.watch(subscribedPodcastsManagerProvider).value?.contains(feedUrl) ??
        false;

    return Scaffold(
      appBar: isMobile ? null : const HeaderBar(),
      body: RefreshIndicator(
        onRefresh: isSubscribed
            ? () => ref
                  .read(podcastUpdatesManagerProvider.notifier)
                  .run(
                    PodcastUpdateCapsule(
                      feedUrls: [feedUrl],
                      type: PodcastUpdateType.update,
                    ),
                  )
            : () async {},
        child: AdaptiveMultiLayoutBody(
          header: PodcastPageHeader(feedUrl: feedUrl),
          sliverBody: (constraints) => SliverPodcastPageList(feedUrl: feedUrl),
          controlPanel: PodcastPageControlPanel(feedUrl: feedUrl),
          secondControlPanel: (showSearch
              ? PodcastPageSearchField(feedUrl: feedUrl, sliver: false)
              : null),
          secondSliverControlPanel: (showSearch
              ? PodcastPageSearchField(feedUrl: feedUrl, sliver: true)
              : null),
        ),
      ),
    );
  }
}
