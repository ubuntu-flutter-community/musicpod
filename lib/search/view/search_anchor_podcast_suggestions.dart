import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/icons.dart';
import '../../common/view/progress.dart';
import '../../common/view/safe_network_image.dart';
import '../../extensions/build_context_x.dart';
import '../../podcasts/view/podcast_page.dart';
import '../manager/podcast_quick_search_manager.dart';

class SearchAnchorPodcastSuggestions extends ConsumerWidget {
  const SearchAnchorPodcastSuggestions({
    super.key,
    required this.query,
    required this.onDismiss,
  });

  final String query;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final trimmed = query.trim();
    if (trimmed.length < 2) return const SizedBox.shrink();

    final searchAsync = ref.watch(podcastQuickSearchManagerProvider(trimmed));

    return searchAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(A.smallSpacing),
        child: Center(child: Progress()),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (result) {
        final items = (result?.items ?? const [])
            .where((item) => item.feedUrl?.isNotEmpty == true)
            .take(6)
            .toList();

        if (items.isEmpty) {
          return ListTile(
            dense: true,
            title: Text(
              l10n.noPodcastFound,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          spacing: A.tinySpacing,
          children: [
            for (final item in items)
              ListTile(
                dense: true,
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(A.tinySpacing),
                  child: SafeNetworkImage(
                    url: item.artworkUrl600 ?? item.artworkUrl100 ?? '',
                    width: A.extraBigSpacing,
                    height: A.extraBigSpacing,
                    fit: BoxFit.cover,
                    errorWidget: Icon(Iconz.podcast, size: A.iconSize),
                  ),
                ),
                title: Text(
                  item.collectionName ?? item.trackName ?? l10n.podcast,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: item.artistName == null
                    ? null
                    : Text(
                        item.artistName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                onTap: () {
                  final feedUrl = item.feedUrl!;
                  final genre =
                      item.primaryGenreName ?? item.genre?.firstOrNull?.name;
                  onDismiss();
                  ref
                      .read(routingManagerProvider.notifier)
                      .push(
                        pageId: feedUrl,
                        builder: (_) =>
                            PodcastPage(feedUrl: feedUrl, genre: genre),
                      );
                },
              ),
          ],
        );
      },
    );
  }
}
