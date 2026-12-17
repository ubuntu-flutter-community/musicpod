import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_card.dart';
import '../../common/view/audio_card_bottom.dart';
import '../../common/view/theme.dart';
import '../../discover/view/discover_podcast_card.dart';
import '../../discover/view/discover_section_header.dart';
import '../../extensions/build_context_x.dart';
import '../../podcasts/service/podcast_service.dart';
import '../manager/podcast_quick_search_manager.dart';

class SliverSearchResultsPodcasts extends ConsumerStatefulWidget {
  const SliverSearchResultsPodcasts({super.key, required this.query});

  final String query;

  @override
  ConsumerState<SliverSearchResultsPodcasts> createState() =>
      _SliverSearchResultsPodcastsState();
}

class _SliverSearchResultsPodcastsState
    extends ConsumerState<SliverSearchResultsPodcasts> {
  int _limit = PodcastQuickSearchManager.pageDefaultLimit;

  @override
  void didUpdateWidget(covariant SliverSearchResultsPodcasts oldWidget) {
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

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: DiscoverSectionHeader(title: l10n.podcasts)),
        searchAsync.when(
          loading: () => SliverGrid.builder(
            itemCount: 8,
            gridDelegate: audioCardGridDelegate,
            itemBuilder: (_, _) =>
                const AudioCard(bottom: AudioCardBottom(text: '')),
          ),
          error: (_, _) => SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: A.smallSpacing),
              child: Text(l10n.noPodcastFound),
            ),
          ),
          data: (result) {
            final items = (result?.items ?? const [])
                .where((item) => item.feedUrl?.isNotEmpty == true)
                .toList();
            if (items.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: A.smallSpacing),
                  child: Text(
                    l10n.noPodcastFound,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            }

            final canLoadMore =
                _limit < PodcastService.podcastMaxLimit &&
                items.length >= _limit;

            return SliverMainAxisGroup(
              slivers: [
                SliverGrid.builder(
                  itemCount: items.length,
                  gridDelegate: audioCardGridDelegate,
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
                            _limit = (_limit + 24).clamp(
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
        ),
      ],
    );
  }
}
