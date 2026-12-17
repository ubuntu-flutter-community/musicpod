import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:radio_browser_api/radio_browser_api.dart';

import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/icons.dart';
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

class SliverSearchResultsRadio extends ConsumerStatefulWidget {
  const SliverSearchResultsRadio({super.key, required this.query});

  final String query;

  @override
  ConsumerState<SliverSearchResultsRadio> createState() =>
      _SliverSearchResultsRadioState();
}

class _SliverSearchResultsRadioState
    extends ConsumerState<SliverSearchResultsRadio> {
  int _limit = RadioQuickSearchManager.pageDefaultLimit;

  @override
  void didUpdateWidget(covariant SliverSearchResultsRadio oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query) {
      _limit = RadioQuickSearchManager.pageDefaultLimit;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final normalized = widget.query.trim().toLowerCase();
    final stationsAsync = ref.watch(
      radioQuickSearchManagerProvider(widget.query, limit: _limit),
    );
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
    ].take(12).toList();

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: DiscoverSectionHeader(title: l10n.radio)),
        if (matchingTags.isNotEmpty)
          SliverToBoxAdapter(
            child: SearchResultsChipStrip(
              title: l10n.tags,
              tiles: [
                for (final tag in matchingTags)
                  DiscoverGenreTile(
                    label: tag.name.capitalized,
                    trailing: favTags.contains(tag.name)
                        ? Icon(Iconz.starFilled, size: A.tinyButtonIconSize)
                        : null,
                    onTap: () => ref
                        .read(routingManagerProvider.notifier)
                        .push(
                          pageId: 'radio-tag:${tag.name}',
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
                      ref.invalidate(
                        radioQuickSearchManagerProvider(
                          widget.query,
                          limit: _limit,
                        ),
                      );
                    },
                    icon: Icon(Iconz.refresh, size: A.iconSize),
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

            final canLoadMore = stations.length >= _limit;

            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: SearchResultsSubHeader(title: l10n.stations),
                ),
                SliverRadioStationGrid(
                  key: ValueKey(widget.query),
                  stations: stations,
                  canLoadMore: canLoadMore,
                  onLoadMore: () => setState(() => _limit += 32),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
