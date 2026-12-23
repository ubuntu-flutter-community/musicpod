import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/data/play_anywhere_param.dart';
import '../../app/play_anywhere_manager.dart';
import '../../app/routing_manager.dart';
import '../../common/view/audio_card.dart';
import '../../common/view/audio_card_bottom.dart';
import '../../common/view/audio_page_type.dart';
import '../../common/view/safe_network_image.dart';
import '../../extensions/build_context_x.dart';
import '../manager/podcast_short_info_manager.dart';

import '../../common/theme/app_layout.dart';

class PodcastCollectionCard extends ConsumerWidget {
  const PodcastCollectionCard({
    super.key,
    required this.feedUrl,
    required this.hasUpdated,
  });

  final String feedUrl;
  final bool hasUpdated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final shortInfo = ref.watch(podcastShortInfoManagerProvider(feedUrl)).value;
    final trimmedUrl = shortInfo?.imageUrl?.trim();
    return AudioCard(
      image: trimmedUrl == null || trimmedUrl.isEmpty
          ? Center(
              child: Icon(
                context.icons.podcast,
                size: AppLayout.audioCardDimension * 0.7,
              ),
            )
          : SafeNetworkImage(
              url: trimmedUrl,
              fit: BoxFit.cover,
              height: AppLayout.audioCardDimension,
              width: AppLayout.audioCardDimension,
              cacheHeight: (AppLayout.audioCardDimension * 2).toInt(),
              cacheWidth: (AppLayout.audioCardDimension * 2).toInt(),
              loadingWidget: const Center(),
              errorWidget: Center(
                child: Icon(
                  context.icons.podcast,
                  size: AppLayout.audioCardDimension * 0.7,
                ),
              ),
            ),
      bottom: AudioCardBottom(
        style: hasUpdated
            ? theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ) ??
                  TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  )
            : null,
        text: shortInfo?.name ?? context.l10n.podcast,
      ),
      onPlay: () => ref
          .read(playAnywhereManagerProvider.notifier)
          .play(
            PlayAnywhereParam(
              pageId: feedUrl,
              audioPageType: AudioPageType.podcast,
            ),
          ),
      onTap: () =>
          ref.read(routingManagerProvider.notifier).push(pageId: feedUrl),
    );
  }
}
