import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/error_page.dart';
import '../../common/view/no_search_result_page.dart';
import '../../common/view/progress.dart';
import '../../extensions/build_context_x.dart';
import '../../radio/manager/radio_discover_manager.dart';
import '../../radio/manager/radio_manager.dart';
import '../../radio/view/sliver_radio_station_grid.dart';

class SliverDiscoverRadio extends ConsumerWidget {
  const SliverDiscoverRadio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discoverAsync = ref.watch(radioDiscoverManagerProvider);
    final limit = ref.watch(
      radioDiscoverFilterManagerProvider.select((f) => f.limit),
    );

    return discoverAsync.when(
      skipLoadingOnRefresh: false,
      loading: () => const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Progress()),
      ),
      error: (error, stackTrace) => SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorBody(
          error: error,
          stackTrace: stackTrace,
          onRetry: () {
            ref.read(radioManagerProvider.notifier).reconnect();
            ref.read(radioDiscoverManagerProvider.notifier).refresh();
          },
        ),
      ),
      data: (stations) {
        if (stations.isEmpty) {
          return SliverNoSearchResultPage(
            message: Text(context.l10n.noStationFound),
          );
        }

        return SliverRadioStationGrid(
          stations: stations,
          canLoadMore: stations.length >= limit,
          onLoadMore: () => ref
              .read(radioDiscoverFilterManagerProvider.notifier)
              .incrementLimit(),
        );
      },
    );
  }
}
