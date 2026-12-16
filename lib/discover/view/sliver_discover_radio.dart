import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/error_page.dart';
import '../../common/view/no_search_result_page.dart';
import '../../common/view/progress.dart';
import '../../extensions/build_context_x.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/manager/play_pause_manager.dart';
import '../../radio/manager/radio_discover_manager.dart';
import 'discover_radio_station_tile.dart';

class SliverDiscoverRadio extends ConsumerWidget {
  const SliverDiscoverRadio({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discoverAsync = ref.watch(radioDiscoverManagerProvider);
    final limit = ref.watch(
      radioDiscoverFilterManagerProvider.select((f) => f.limit),
    );
    final playing = ref.watch(playPauseManagerProvider);
    final currentAudio = ref.watch(currentAudioManagerProvider);

    return discoverAsync.when(
      loading: () => const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Progress()),
      ),
      error: (error, stackTrace) => SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorBody(
          error: error,
          stackTrace: stackTrace,
          onRetry: () =>
              ref.read(radioDiscoverManagerProvider.notifier).refresh(),
        ),
      ),
      data: (stations) {
        if (stations.isEmpty) {
          return SliverNoSearchResultPage(
            message: Text(context.l10n.noStationFound),
          );
        }

        final canLoadMore = stations.length >= limit;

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
                    width: width,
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
                      onPressed: () => ref
                          .read(radioDiscoverFilterManagerProvider.notifier)
                          .incrementLimit(),
                      child: Text(context.l10n.loadMore),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
