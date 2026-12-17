import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:radio_browser_api/radio_browser_api.dart';

import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/icons.dart';
import '../../common/view/progress.dart';
import '../../discover/view/discover_genre_tile.dart';
import '../../discover/view/discover_radio_station_tile.dart';
import '../../discover/view/discover_section_header.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/string_x.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/manager/play_pause_manager.dart';
import '../../radio/manager/radio_fav_tag_manager.dart';
import '../../radio/manager/radio_load_tags_manager.dart';
import '../../radio/view/radio_tag_page.dart';
import '../manager/radio_quick_search_manager.dart';

class SliverSearchResultsRadio extends ConsumerStatefulWidget {
  const SliverSearchResultsRadio({
    super.key,
    required this.query,
    required this.width,
  });

  final String query;
  final double width;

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
    final playing = ref.watch(playPauseManagerProvider);
    final currentAudio = ref.watch(currentAudioManagerProvider);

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
            child: Padding(
              padding: const EdgeInsets.only(bottom: A.defaultSpacing),
              child: SizedBox(
                height: A.desktopButtonHeight,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: matchingTags.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: A.smallSpacing),
                  itemBuilder: (context, index) {
                    final tag = matchingTags[index];
                    final isFav = favTags.contains(tag.name);
                    return SizedBox(
                      width: 170,
                      child: DiscoverGenreTile(
                        label: tag.name.capitalized,
                        trailing: isFav
                            ? Icon(Iconz.starFilled, size: A.tinyButtonIconSize)
                            : null,
                        onTap: () => ref
                            .read(routingManagerProvider.notifier)
                            .push(
                              pageId: 'radio-tag:${tag.name}',
                              builder: (_) => RadioTagPage(tag: tag.name),
                            ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        stationsAsync.when(
          loading: () => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(A.defaultSpacing),
              child: Center(child: Progress()),
            ),
          ),
          error: (_, _) => SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: A.smallSpacing),
              child: Text(l10n.noStationFound),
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
                SliverList.builder(
                  itemCount: stations.length,
                  itemBuilder: (context, index) {
                    final station = stations[index];
                    final selected = currentAudio?.uuid == station.uuid;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: A.smallestSpacing),
                      child: DiscoverRadioStationTile(
                        key: ValueKey(station.uuid),
                        station: station,
                        selected: selected,
                        width: widget.width,
                        currentAudio: currentAudio,
                        playing: playing,
                      ),
                    );
                  },
                ),
                if (canLoadMore)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: A.defaultSpacing),
                      child: Center(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _limit += 32),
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
