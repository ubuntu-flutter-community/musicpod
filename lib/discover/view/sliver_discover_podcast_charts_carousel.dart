import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_card.dart';
import '../../common/view/audio_card_bottom.dart';
import '../../common/view/icons.dart';
import '../../common/view/scrollable_horizontal_bar.dart';
import '../../common/view/theme.dart';
import '../../extensions/build_context_x.dart';
import '../../podcasts/data/podcast_genre.dart';
import '../../podcasts/manager/podcast_charts_manager.dart';
import '../../podcasts/view/podcast_charts_region_button.dart';
import 'discover_podcast_card.dart';
import 'discover_section_header.dart';
import 'podcast_genre_charts_page.dart';

class SliverDiscoverPodcastChartsCarousel extends ConsumerWidget {
  const SliverDiscoverPodcastChartsCarousel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final chartsAsync = ref.watch(
      podcastChartsManagerProvider(genre: PodcastGenre.all, limit: 20),
    );
    final carouselHeight =
        audioCardDimension + A.audioCardBottomHeight + A.smallSpacing;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: DiscoverSectionHeader(
            title: '${l10n.podcasts} · ${l10n.charts}',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: A.tinySpacing,
              children: [
                const PodcastChartsRegionButton(),
                TextButton(
                  onPressed: () => ref
                      .read(routingManagerProvider.notifier)
                      .push(
                        pageId: PageIDs.podcastCharts(PodcastGenre.all.id),
                        builder: (_) => const PodcastGenreChartsPage(
                          genre: PodcastGenre.all,
                        ),
                      ),
                  child: Text(l10n.all),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: carouselHeight,
            child: chartsAsync.when(
              loading: () => ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 10,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: A.compactSpacing),
                itemBuilder: (_, _) => SizedBox(
                  width: audioCardDimension,
                  child: const AudioCard(bottom: AudioCardBottom(text: '')),
                ),
              ),
              error: (_, _) => Center(
                child: OutlinedButton.icon(
                  onPressed: () => ref
                      .read(
                        podcastChartsManagerProvider(
                          genre: PodcastGenre.all,
                          limit: 20,
                        ).notifier,
                      )
                      .refresh(),
                  icon: Icon(Iconz.refresh, size: A.iconSize),
                  label: Text(l10n.retry),
                ),
              ),
              data: (result) {
                final items = result?.items ?? const [];
                if (items.isEmpty) {
                  return Center(child: Text(l10n.noPodcastFound));
                }
                return ScrollableHorizontalBar(
                  scrollStep: audioCardDimension * 2,
                  scrollViewBuilder: (context, controller) =>
                      ListView.separated(
                        controller: controller,
                        scrollDirection: Axis.horizontal,
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: A.compactSpacing),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return SizedBox(
                            width: audioCardDimension,
                            child: DiscoverPodcastCard(
                              key: ValueKey(item.feedUrl ?? index),
                              item: item,
                            ),
                          );
                        },
                      ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
