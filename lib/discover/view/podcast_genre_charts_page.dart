import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_card.dart';
import '../../common/view/audio_card_bottom.dart';
import '../../common/view/error_page.dart';
import '../../common/view/header_bar.dart';
import '../../common/view/no_search_result_page.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../../podcasts/data/podcast_charts_filter.dart';
import '../../podcasts/data/podcast_genre.dart';
import '../../podcasts/manager/podcast_charts_manager.dart';
import '../../podcasts/service/podcast_service.dart';
import '../../podcasts/view/podcast_charts_region_button.dart';
import 'discover_podcast_card.dart';

class PodcastGenreChartsPage extends ConsumerStatefulWidget {
  const PodcastGenreChartsPage({super.key, required this.genre});

  final PodcastGenre genre;

  @override
  ConsumerState<PodcastGenreChartsPage> createState() =>
      _PodcastGenreChartsPageState();
}

class _PodcastGenreChartsPageState
    extends ConsumerState<PodcastGenreChartsPage> {
  int _limit = PodcastChartsFilter.defaultLimit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chartsAsync = ref.watch(
      podcastChartsManagerProvider(genre: widget.genre, limit: _limit),
    );
    final title = widget.genre == PodcastGenre.all
        ? '${l10n.podcasts} · ${l10n.charts}'
        : widget.genre.localize(l10n);

    return Scaffold(
      appBar: const HeaderBar(),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: kGridPadding.copyWith(bottom: A.smallSpacing),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const PodcastChartsRegionButton(),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: kGridPadding.copyWith(bottom: bottomPlayerPageGap),
            sliver: chartsAsync.when(
              skipLoadingOnRefresh: false,
              loading: () => SliverGrid.builder(
                itemCount: 24,
                gridDelegate: audioCardGridDelegate,
                itemBuilder: (_, _) =>
                    const AudioCard(bottom: AudioCardBottom(text: '')),
              ),
              error: (error, stackTrace) => SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorBody(
                  error: error,
                  stackTrace: stackTrace,
                  onRetry: () => ref
                      .read(
                        podcastChartsManagerProvider(
                          genre: widget.genre,
                          limit: _limit,
                        ).notifier,
                      )
                      .refresh(),
                ),
              ),
              data: (result) {
                final items = result?.items ?? const [];
                if (items.isEmpty) {
                  return SliverNoSearchResultPage(
                    message: Text(l10n.noPodcastFound),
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
                                _limit = (_limit + 16).clamp(
                                  PodcastChartsFilter.defaultLimit,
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
          ),
        ],
      ),
    );
  }
}
