import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_card.dart';
import '../../common/view/audio_card_bottom.dart';
import '../../common/view/no_search_result_page.dart';
import '../../discover/view/discover_podcast_card.dart';
import '../../extensions/build_context_x.dart';
import '../../podcasts/service/podcast_service.dart';
import '../manager/podcast_quick_search_manager.dart';

import '../../common/theme/app_layout.dart';

class SliverSearchResultsPodcastsFull extends ConsumerStatefulWidget {
  const SliverSearchResultsPodcastsFull({super.key, required this.query});

  final String query;

  @override
  ConsumerState<SliverSearchResultsPodcastsFull> createState() =>
      _SliverSearchResultsPodcastsFullState();
}

class _SliverSearchResultsPodcastsFullState
    extends ConsumerState<SliverSearchResultsPodcastsFull> {
  int _limit = PodcastQuickSearchManager.pageDefaultLimit;

  @override
  void didUpdateWidget(covariant SliverSearchResultsPodcastsFull oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      _limit = PodcastQuickSearchManager.pageDefaultLimit;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final searchAsync = ref.watch(
      podcastQuickSearchManagerProvider(widget.query, limit: _limit),
    );

    return searchAsync.when(
      loading: () => SliverGrid.builder(
        itemCount: PodcastQuickSearchManager.pageDefaultLimit,
        gridDelegate: AppLayout.audioCardGridDelegate,
        itemBuilder: (_, _) =>
            const AudioCard(bottom: AudioCardBottom(text: '')),
      ),
      error: (_, _) =>
          SliverNoSearchResultPage(message: Text(l10n.noPodcastFound)),
      data: (result) {
        final items = (result?.items ?? const [])
            .where((item) => item.feedUrl?.isNotEmpty == true)
            .toList();
        if (items.isEmpty) {
          return SliverNoSearchResultPage(message: Text(l10n.noPodcastFound));
        }

        final canLoadMore =
            _limit < PodcastService.podcastMaxLimit && items.length >= _limit;

        return SliverMainAxisGroup(
          slivers: [
            SliverGrid.builder(
              itemCount: items.length,
              gridDelegate: AppLayout.audioCardGridDelegate,
              itemBuilder: (context, index) {
                final item = items[index];
                return DiscoverPodcastCard(
                  key: ValueKey(item.feedUrl ?? index),
                  item: item,
                );
              },
            ),
            if (canLoadMore)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: A.defaultSpacing),
                  child: Center(
                    child: OutlinedButton(
                      onPressed: () => setState(() {
                        _limit = (_limit + 16).clamp(
                          PodcastQuickSearchManager.pageDefaultLimit,
                          PodcastService.podcastMaxLimit,
                        );
                      }),
                      child: Text(l10n.loadMore),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
