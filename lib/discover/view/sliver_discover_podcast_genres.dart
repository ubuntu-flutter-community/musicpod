import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/scrollable_horizontal_bar.dart';
import '../../extensions/build_context_x.dart';
import '../../podcasts/data/podcast_genre.dart';
import '../../podcasts/manager/podcast_load_genres_manager.dart';
import 'discover_genre_tile.dart';
import 'discover_section_header.dart';
import 'podcast_genre_charts_page.dart';

class SliverDiscoverPodcastGenres extends ConsumerWidget {
  const SliverDiscoverPodcastGenres({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final genresAsync = ref.watch(podcastLoadGenresManagerProvider);
    final genres = (genresAsync.value ?? const <PodcastGenre>[])
        .where((g) => g != PodcastGenre.all)
        .toList();

    if (genres.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    const rowCount = 3;
    const tileHeight = A.desktopButtonHeight;
    const gridHeight = rowCount * tileHeight + (rowCount - 1) * A.smallSpacing;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: DiscoverSectionHeader(
            title: '${l10n.podcasts} · ${l10n.genres}',
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: gridHeight,
            child: ScrollableHorizontalBar(
              scrollViewBuilder: (context, controller) => GridView.builder(
                controller: controller,
                scrollDirection: Axis.horizontal,
                itemCount: genres.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: rowCount,
                  mainAxisSpacing: A.smallSpacing,
                  crossAxisSpacing: A.smallSpacing,
                  mainAxisExtent: 190,
                ),
                itemBuilder: (context, index) {
                  final genre = genres[index];
                  return DiscoverGenreTile(
                    label: genre.localize(l10n),
                    onTap: () => ref
                        .read(routingManagerProvider.notifier)
                        .push(
                          pageId: PageIDs.podcastCharts(genre.id),
                          builder: (_) => PodcastGenreChartsPage(genre: genre),
                        ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
