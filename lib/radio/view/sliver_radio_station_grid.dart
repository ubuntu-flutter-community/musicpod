import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/data/audio.dart';
import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/manager/play_pause_manager.dart';
import '../../search/view/search_result_radio_card.dart';
import '../data/radio_station_filter.dart';
import 'radio_station_filter_bar.dart';

class SliverRadioStationGrid extends ConsumerStatefulWidget {
  const SliverRadioStationGrid({
    super.key,
    required this.stations,
    this.canLoadMore = false,
    this.onLoadMore,
    this.showFilterBar = true,
  });

  final List<Audio> stations;
  final bool canLoadMore;
  final void Function()? onLoadMore;
  final bool showFilterBar;

  @override
  ConsumerState<SliverRadioStationGrid> createState() =>
      _SliverRadioStationGridState();
}

class _SliverRadioStationGridState
    extends ConsumerState<SliverRadioStationGrid> {
  RadioStationFilter _filter = const RadioStationFilter();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final playing = ref.watch(playPauseManagerProvider);
    final currentAudio = ref.watch(currentAudioManagerProvider);
    final filteredStations = _filter.apply(widget.stations);

    return SliverMainAxisGroup(
      slivers: [
        if (widget.showFilterBar && widget.stations.length > 1)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: A.compactSpacing),
              child: RadioStationFilterBar(
                stations: widget.stations,
                filter: _filter,
                onChanged: (next) => setState(() => _filter = next),
              ),
            ),
          ),
        if (filteredStations.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: A.defaultSpacing),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: A.smallSpacing,
                children: [
                  Text(
                    l10n.noStationFound,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (_filter.isActive)
                    OutlinedButton(
                      onPressed: () => setState(
                        () => _filter = RadioStationFilter(sort: _filter.sort),
                      ),
                      child: Text(l10n.reset),
                    ),
                ],
              ),
            ),
          )
        else
          SliverGrid.builder(
            itemCount: filteredStations.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: A.playerExplorerWidth,
              mainAxisExtent: A.radioSearchCardHeight,
              crossAxisSpacing: A.defaultSpacing,
              mainAxisSpacing: A.compactSpacing,
            ),
            itemBuilder: (context, index) {
              final station = filteredStations[index];
              final selected = currentAudio?.uuid == station.uuid;
              return SearchResultRadioCard(
                key: ValueKey(station.uuid),
                station: station,
                selected: selected,
                playing: playing,
              );
            },
          ),
        if (widget.canLoadMore && widget.onLoadMore != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: A.defaultSpacing),
              child: Center(
                child: OutlinedButton(
                  onPressed: widget.onLoadMore,
                  child: Text(l10n.loadMore),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
