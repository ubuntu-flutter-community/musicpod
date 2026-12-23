import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_card.dart';
import '../../common/view/audio_card_bottom.dart';
import '../../discover/view/discover_podcast_card.dart';
import '../../discover/view/discover_section_header.dart';
import '../../extensions/build_context_x.dart';
import '../manager/podcast_quick_search_manager.dart';
import 'search_section_results_page.dart';

import '../../common/theme/app_layout.dart';

class SliverSearchResultsPodcasts extends ConsumerWidget {
  const SliverSearchResultsPodcasts({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final searchAsync = ref.watch(podcastQuickSearchManagerProvider(query));
    final items = (searchAsync.value?.items ?? const [])
        .where((item) => item.feedUrl?.isNotEmpty == true)
        .toList();

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final layout = AppLayout.audioCardGridDelegate.getLayout(constraints);
        final crossAxisCount = layout is SliverGridRegularTileLayout
            ? layout.crossAxisCount
            : 2;

        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: DiscoverSectionHeader(
                title: l10n.podcasts,
                trailing: items.isNotEmpty
                    ? TextButton(
                        onPressed: () => ref
                            .read(routingManagerProvider.notifier)
                            .push(
                              pageId: PageIDs.searchPodcasts(query),
                              builder: (_) => SearchSectionResultsPage(
                                query: query,
                                section: SearchResultsSection.podcasts,
                              ),
                            ),
                        child: Text(l10n.more),
                      )
                    : null,
              ),
            ),
            searchAsync.when(
              loading: () => SliverGrid.builder(
                itemCount: crossAxisCount,
                gridDelegate: AppLayout.audioCardGridDelegate,
                itemBuilder: (_, _) =>
                    const AudioCard(bottom: AudioCardBottom(text: '')),
              ),
              error: (_, _) => SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: A.smallSpacing),
                  child: Text(l10n.noPodcastFound),
                ),
              ),
              data: (_) {
                if (items.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: A.smallSpacing,
                      ),
                      child: Text(
                        l10n.noPodcastFound,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }

                return SliverGrid.builder(
                  itemCount: math.min(items.length, crossAxisCount),
                  gridDelegate: AppLayout.audioCardGridDelegate,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return DiscoverPodcastCard(
                      key: ValueKey(item.feedUrl ?? index),
                      item: item,
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }
}
