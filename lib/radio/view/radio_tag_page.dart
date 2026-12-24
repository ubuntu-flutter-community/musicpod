import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/error_page.dart';
import '../../common/view/header_bar.dart';
import '../../common/view/no_search_result_page.dart';
import '../../common/view/progress.dart';
import '../../common/theme/app_layout.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../manager/radio_fav_tag_manager.dart';
import '../manager/radio_tag_stations_manager.dart';
import 'radio_connect_mixin.dart';
import 'sliver_radio_station_grid.dart';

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

    final titleWidget = Text(
      widget.tag,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final actions = [
      IconButton(
        tooltip: context.l10n.tags,
        onPressed: () => ref
            .read(radioFavTagManagerProvider.notifier)
            .toggleFavRadioTag(normalizedTag),
        icon: Icon(isFav ? context.icons.starFilled : context.icons.star),
      ),
    ];

    return Scaffold(
      appBar: isMobile ? null : HeaderBar(title: titleWidget, actions: actions),
      body: CustomScrollView(
        slivers: [
          if (isMobile) SliverHeaderBar(title: titleWidget, actions: actions),
          SliverPadding(
            padding: AppLayout.gridPadding,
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

                return SliverRadioStationGrid(
                  key: ValueKey(normalizedTag),
                  stations: stations,
                  canLoadMore: stations.length >= _limit,
                  onLoadMore: () => setState(() => _limit += 32),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
