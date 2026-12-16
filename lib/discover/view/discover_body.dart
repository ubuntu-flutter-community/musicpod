import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../radio/view/radio_connect_mixin.dart';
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
        SliverPadding(
          padding: kGridPadding.copyWith(
            top: A.defaultSpacing,
            bottom: A.bigSpacing,
          ),
          sliver: const SliverDiscoverPodcastChartsCarousel(),
        ),
        SliverPadding(
          padding: kGridPadding.copyWith(top: 0, bottom: A.bigSpacing),
          sliver: const SliverDiscoverPodcastGenres(),
        ),
        SliverPadding(
          padding: kGridPadding.copyWith(top: 0, bottom: A.bigSpacing),
          sliver: const SliverDiscoverRadioPicks(),
        ),
        SliverPadding(
          padding: kGridPadding.copyWith(top: 0, bottom: bottomPlayerPageGap),
          sliver: const SliverDiscoverRadioTags(),
        ),
      ],
    );
  }
}
