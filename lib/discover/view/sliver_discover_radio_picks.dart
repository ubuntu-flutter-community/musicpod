import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/data/play_anywhere_param.dart';
import '../../app/play_anywhere_manager.dart';
import '../../app/routing_manager.dart';
import '../../common/data/audio.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_page_type.dart';
import '../../common/view/audio_tile_image.dart';
import '../../common/view/icons.dart';
import '../../common/view/progress.dart';
import '../../common/view/scrollable_horizontal_bar.dart';
import '../../common/view/stared_station_icon_button.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/theme_data_x.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/manager/play_pause_manager.dart';
import '../../radio/manager/radio_discover_manager.dart';
import '../../radio/view/station_page.dart';
import 'discover_section_header.dart';
import 'radio_discover_stations_page.dart';

class SliverDiscoverRadioPicks extends ConsumerWidget {
  const SliverDiscoverRadioPicks({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final discoverAsync = ref.watch(radioDiscoverManagerProvider);
    final playing = ref.watch(playPauseManagerProvider);
    final currentAudio = ref.watch(currentAudioManagerProvider);

    const rowCount = 3;
    const tileHeight = 60.0;
    const gridHeight = rowCount * tileHeight + (rowCount - 1) * A.smallSpacing;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: DiscoverSectionHeader(
            title: l10n.radio,
            trailing: TextButton(
              onPressed: () => ref
                  .read(routingManagerProvider.notifier)
                  .push(
                    pageId: 'radio-discover',
                    builder: (_) => const RadioDiscoverStationsPage(),
                  ),
              child: Text(l10n.all),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: gridHeight,
            child: discoverAsync.when(
              loading: () => const Center(child: Progress()),
              error: (_, _) => Center(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      ref.read(radioDiscoverManagerProvider.notifier).refresh(),
                  icon: Icon(Iconz.refresh, size: A.iconSize),
                  label: Text(l10n.retry),
                ),
              ),
              data: (stations) {
                final picks = stations.take(24).toList();
                if (picks.isEmpty) {
                  return Center(child: Text(l10n.noStationFound));
                }
                return ScrollableHorizontalBar(
                  scrollStep: 320,
                  scrollViewBuilder: (context, controller) => GridView.builder(
                    controller: controller,
                    scrollDirection: Axis.horizontal,
                    itemCount: picks.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: rowCount,
                          mainAxisSpacing: A.compactSpacing,
                          crossAxisSpacing: A.smallSpacing,
                          mainAxisExtent: 310,
                        ),
                    itemBuilder: (context, index) {
                      final station = picks[index];
                      final selected = currentAudio?.uuid == station.uuid;
                      return _DiscoverRadioPickTile(
                        key: ValueKey(station.uuid),
                        station: station,
                        selected: selected,
                        playing: playing,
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

class _DiscoverRadioPickTile extends ConsumerWidget {
  const _DiscoverRadioPickTile({
    super.key,
    required this.station,
    required this.selected,
    required this.playing,
  });

  final Audio station;
  final bool selected;
  final bool playing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;

    return Material(
      color: selected
          ? context.colorScheme.surfaceContainerHighest
          : context.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(A.buttonRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => ref
            .read(playAnywhereManagerProvider.notifier)
            .play(
              PlayAnywhereParam(
                pageId: station.uuid!,
                audioPageType: AudioPageType.radio,
              ),
            ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: A.smallSpacing),
          child: Row(
            spacing: A.compactSpacing,
            children: [
              AudioTileImage(size: kAudioTrackWidth, audio: station),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => ref
                          .read(routingManagerProvider.notifier)
                          .push(
                            pageId: station.uuid!,
                            builder: (_) => StationPage(uuid: station.uuid!),
                          ),
                      child: Text(
                        station.title ?? context.l10n.station,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: selected ? theme.contrastyPrimary : null,
                        ),
                      ),
                    ),
                    if (station.tags?.isNotEmpty == true)
                      Text(
                        station.tags!.take(2).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              StaredStationIconButton(
                audio: station,
                color: selected && playing ? theme.contrastyPrimary : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
