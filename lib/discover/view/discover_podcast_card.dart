import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:podcast_search/podcast_search.dart';

import '../../app/data/play_anywhere_param.dart';
import '../../app/play_anywhere_manager.dart';
import '../../app/routing_manager.dart';
import '../../common/view/audio_card.dart';
import '../../common/view/audio_card_bottom.dart';
import '../../common/view/audio_page_type.dart';
import '../../common/view/safe_network_image.dart';
import '../../extensions/build_context_x.dart';
import '../../podcasts/view/podcast_page.dart';

import '../../common/theme/app_layout.dart';

class DiscoverPodcastCard extends ConsumerWidget {
  const DiscoverPodcastCard({super.key, required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedUrl = item.feedUrl;
    final genre = item.primaryGenreName ?? item.genre?.firstOrNull?.name;

    return AudioCard(
      bottom: AudioCardBottom(text: item.collectionName ?? item.trackName),
      image: SafeNetworkImage(
        url: item.artworkUrl600 ?? item.artworkUrl100 ?? '',
        fit: BoxFit.cover,
        height: AppLayout.audioCardDimension,
        width: AppLayout.audioCardDimension,
        cacheHeight: AppLayout.audioCardDimension.toInt(),
        cacheWidth: AppLayout.audioCardDimension.toInt(),
        loadingWidget: const Center(),
        errorWidget: Center(
          child: Icon(
            context.icons.podcast,
            size: AppLayout.audioCardDimension * 0.7,
          ),
        ),
      ),
      onPlay: feedUrl == null
          ? null
          : () => ref
                .read(playAnywhereManagerProvider.notifier)
                .play(
                  PlayAnywhereParam(
                    pageId: feedUrl,
                    audioPageType: AudioPageType.podcast,
                  ),
                ),
      onTap: () {
        if (feedUrl == null || feedUrl.isEmpty) {
          context.toast(Text(context.l10n.podcastFeedIsEmpty));
          return;
        }
        ref
            .read(routingManagerProvider.notifier)
            .push(
              builder: (context) => PodcastPage(feedUrl: feedUrl, genre: genre),
              pageId: feedUrl,
            );
      },
    );
  }
}
