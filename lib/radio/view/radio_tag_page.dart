import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/error_page.dart';
import '../../common/view/header_bar.dart';
import '../../common/view/icons.dart';
import '../../common/view/no_search_result_page.dart';
import '../../common/view/progress.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../discover/view/discover_radio_station_tile.dart';
import '../../extensions/build_context_x.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/manager/play_pause_manager.dart';
import '../manager/radio_fav_tag_manager.dart';
import '../manager/radio_tag_stations_manager.dart';
import 'radio_connect_mixin.dart';

class RadioTagPage extends ConsumerStatefulWidget {
  const RadioTagPage({super.key, required this.tag});

  final String tag;

  @override
  ConsumerState<RadioTagPage> createState() => _RadioTagPageState();
}

class _RadioTagPageState extends ConsumerState<RadioTagPage>
    with RadioConnectMixin {
  int _limit = RadioTagStationsManager.defaultLimit;

  @override
  Widget build(BuildContext context) {
    registerRadioConnectHandler(context, ref);

    final normalizedTag = widget.tag.toLowerCase();
    final stationsAsync = ref.watch(
      radioTagStationsManagerProvider(normalizedTag, limit: _limit),
    );
    final favTags = ref.watch(radioFavTagManagerProvider).value ?? const {};
    final isFav = favTags.contains(normalizedTag);
    final playing = ref.watch(playPauseManagerProvider);
    final currentAudio = ref.watch(currentAudioManagerProvider);

    return Scaffold(
      appBar: const HeaderBar(),
      body: LayoutBuilder(
        builder: (context, constraints) => CustomScrollView(
          slivers: [
            SliverPadding(
              padding: kGridPadding.copyWith(bottom: A.smallSpacing),
              sliver: SliverToBoxAdapter(
                child: Row(
                  spacing: A.smallSpacing,
                  children: [
                    IconButton(
                      tooltip: context.l10n.tags,
                      onPressed: () => ref
                          .read(radioFavTagManagerProvider.notifier)
                          .toggleFavRadioTag(normalizedTag),
                      icon: Icon(isFav ? Iconz.starFilled : Iconz.star),
                    ),
                    Expanded(
                      child: Text(
                        widget.tag,
                        style: context.textTheme.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: kGridPadding.copyWith(bottom: bottomPlayerPageGap),
              sliver: stationsAsync.when(
                loading: () => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Progress()),
                ),
                error: (error, stackTrace) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorBody(
                    error: error,
                    stackTrace: stackTrace,
                    onRetry: () => ref
                        .read(
                          radioTagStationsManagerProvider(
                            normalizedTag,
                            limit: _limit,
                          ).notifier,
                        )
                        .refresh(),
                  ),
                ),
                data: (stations) {
                  if (stations.isEmpty) {
                    return SliverNoSearchResultPage(
                      message: Text(context.l10n.noStationFound),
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
                            padding: const EdgeInsets.only(
                              bottom: A.smallestSpacing,
                            ),
                            child: DiscoverRadioStationTile(
                              key: ValueKey(station.uuid),
                              station: station,
                              selected: selected,
                              width: constraints.maxWidth,
                              currentAudio: currentAudio,
                              playing: playing,
                            ),
                          );
                        },
                      ),
                      if (canLoadMore)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: A.defaultSpacing,
                            ),
                            child: Center(
                              child: OutlinedButton(
                                onPressed: () => setState(() => _limit += 32),
                                child: Text(context.l10n.loadMore),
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
      ),
    );
  }
}
