import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/theme/app_layout.dart';
import '../../common/view/header_bar.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../radio/view/radio_connect_mixin.dart';
import '../../search/view/musicpod_search_bar.dart';
import 'sliver_discover_podcast_charts_carousel.dart';
import 'sliver_discover_podcast_genres.dart';
import 'sliver_discover_radio_picks.dart';
import 'sliver_discover_radio_tags.dart';

class DiscoverBody extends ConsumerWidget with RadioConnectMixin {
  const DiscoverBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    registerRadioConnectHandler(context, ref);

    return CustomScrollView(
      slivers: [
        if (isMobile)
          context.showMasterPanel
              ? const SliverHeaderBar(
                  title: MusicPodSearchBar(),
                  showSearchBar: false,
                )
              : SliverHeaderBar(title: Text(context.l10n.discover)),
        SliverPadding(
          padding: AppLayout.gridPadding.copyWith(
            top: A.smallSpacing,
            bottom: A.bigSpacing,
          ),
          sliver: const SliverDiscoverPodcastChartsCarousel(),
        ),
        SliverPadding(
          padding: AppLayout.gridPadding.copyWith(top: 0, bottom: A.bigSpacing),
          sliver: const SliverDiscoverPodcastGenres(),
        ),
        SliverPadding(
          padding: AppLayout.gridPadding.copyWith(top: 0, bottom: A.bigSpacing),
          sliver: const SliverDiscoverRadioPicks(),
        ),
        SliverPadding(
          padding: AppLayout.gridPadding.copyWith(top: 0),
          sliver: const SliverDiscoverRadioTags(),
        ),
      ],
    );
  }
}
