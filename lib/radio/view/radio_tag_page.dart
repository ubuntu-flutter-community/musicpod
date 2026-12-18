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
import '../../extensions/build_context_x.dart';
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

    return Scaffold(
      appBar: const HeaderBar(),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: kGridPadding.copyWith(
              top: A.smallSpacing,
              bottom: A.compactSpacing,
            ),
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
