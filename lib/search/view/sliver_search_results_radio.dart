import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:radio_browser_api/radio_browser_api.dart';

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/progress.dart';
import '../../discover/view/discover_genre_tile.dart';
import '../../discover/view/discover_section_header.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/object_x.dart';
import '../../extensions/string_x.dart';
import '../../radio/manager/radio_fav_tag_manager.dart';
import '../../radio/manager/radio_load_tags_manager.dart';
import '../../radio/manager/radio_manager.dart';
import '../../radio/view/radio_tag_page.dart';
import '../../radio/view/sliver_radio_station_grid.dart';
import '../manager/radio_quick_search_manager.dart';
import 'search_results_chip_strip.dart';
import 'search_results_sub_header.dart';
import 'search_section_results_page.dart';

class SliverSearchResultsRadio extends ConsumerWidget {
  const SliverSearchResultsRadio({super.key, required this.query});

  static const int _previewTagLimit = 8;
  static const int _previewStationLimit = 6;

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final normalized = query.trim().toLowerCase();
    final stationsAsync = ref.watch(radioQuickSearchManagerProvider(query));
    final allTags =
        ref.watch(radioLoadTagsManagerProvider).value ?? const <Tag>[];
    final favTags = ref.watch(radioFavTagManagerProvider).value ?? const {};

    final matchingTags = [
      ...allTags.where(
        (t) =>
            favTags.contains(t.name) &&
            t.name.toLowerCase().contains(normalized),
      ),
      ...allTags.where(
        (t) =>
            !favTags.contains(t.name) &&
            t.name.toLowerCase().contains(normalized),
      ),
    ].take(_previewTagLimit).toList();

    final hasResults =
        matchingTags.isNotEmpty || (stationsAsync.value?.isNotEmpty == true);

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: DiscoverSectionHeader(
            title: l10n.radio,
            trailing: hasResults
                ? TextButton(
                    onPressed: () => ref
                        .read(routingManagerProvider.notifier)
                        .push(
                          pageId: PageIDs.searchRadio(query),
                          builder: (_) => SearchSectionResultsPage(
                            query: query,
                            section: SearchResultsSection.radio,
                          ),
                        ),
                    child: Text(l10n.more),
                  )
                : null,
          ),
        ),
        if (matchingTags.isNotEmpty)
          SliverToBoxAdapter(
            child: SearchResultsChipStrip(
              title: l10n.tags,
              tiles: [
                for (final tag in matchingTags)
                  DiscoverGenreTile(
                    label: tag.name.capitalized,
                    trailing: favTags.contains(tag.name)
                        ? Icon(
                            context.icons.starFilled,
                            size: A.tinyButtonIconSize,
                          )
                        : null,
                    onTap: () => ref
                        .read(routingManagerProvider.notifier)
                        .push(
                          pageId: PageIDs.radioTag(tag.name),
                          builder: (_) => RadioTagPage(tag: tag.name),
                        ),
                  ),
              ],
            ),
          ),
        stationsAsync.when(
          skipLoadingOnRefresh: false,
          loading: () => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(A.defaultSpacing),
              child: Center(child: Progress()),
            ),
          ),
          error: (error, _) => SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: A.smallSpacing),
              child: Wrap(
                spacing: A.compactSpacing,
                runSpacing: A.smallSpacing,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    error.localizedErrorMessage(l10n),
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      ref.read(radioManagerProvider.notifier).reconnect();
                      ref.invalidate(radioQuickSearchManagerProvider(query));
                    },
                    icon: Icon(context.icons.refresh, size: A.iconSize),
                    label: Text(l10n.retry),
                  ),
                ],
              ),
            ),
          ),
          data: (stations) {
            if (stations.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: A.smallSpacing),
                  child: Text(
                    l10n.noStationFound,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            }

            return SliverMainAxisGroup(
              slivers: [
                if (matchingTags.isNotEmpty)
                  SliverToBoxAdapter(
                    child: SearchResultsSubHeader(title: l10n.stations),
                  ),
                SliverRadioStationGrid(
                  key: ValueKey(query),
                  stations: stations.take(_previewStationLimit).toList(),
                  showFilterBar: false,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
