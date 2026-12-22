import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/safe_network_image.dart';
import '../../common/view/side_bar_fall_back_image.dart';
import '../../common/view/theme.dart';
import '../manager/podcast_short_info_manager.dart';
import '../../extensions/build_context_x.dart';

class PodcastPageSideBarIcon extends ConsumerWidget {
  const PodcastPageSideBarIcon({super.key, required this.feedUrl});

  final String feedUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(
        podcastShortInfoManagerProvider(
          feedUrl,
        ).select((s) => s.whenData((info) => info?.imageUrl)),
      )
      .when(
        data: (imageUrl) {
          final trimmed = imageUrl?.trim();
          if (trimmed == null || trimmed.isEmpty) {
            return SideBarFallBackImage(child: Icon(context.icons.podcast));
          }

          return ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              width: sideBarImageSize,
              height: sideBarImageSize,
              child: SafeNetworkImage(
                url: trimmed,
                height: sideBarImageSize,
                width: sideBarImageSize,
                cacheHeight: (sideBarImageSize * 2).toInt(),
                cacheWidth: (sideBarImageSize * 2).toInt(),
                fit: BoxFit.fitHeight,
                filterQuality: FilterQuality.medium,
                loadingWidget: Icon(context.icons.podcast),
                errorWidget: Icon(context.icons.podcast),
              ),
            ),
          );
        },
        loading: () => SideBarFallBackImage(child: Icon(context.icons.podcast)),
        error: (_, __) =>
            SideBarFallBackImage(child: Icon(context.icons.podcast)),
      );
}
