import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:radio_browser_api/radio_browser_api.dart';

import '../../app/data/play_anywhere_param.dart';
import '../../app/play_anywhere_manager.dart';
import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_page_type.dart';
import '../../common/view/audio_tile_image.dart';
import '../../common/view/progress.dart';
import '../../extensions/build_context_x.dart';
import '../../radio/manager/radio_fav_tag_manager.dart';
import '../../radio/manager/radio_load_tags_manager.dart';
import '../../radio/view/radio_tag_page.dart';
import '../../radio/view/station_page.dart';
import '../manager/radio_quick_search_manager.dart';

class SearchAnchorRadioSuggestions extends ConsumerWidget {
  const SearchAnchorRadioSuggestions({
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

    final normalized = trimmed.toLowerCase();
    final searchAsync = ref.watch(radioQuickSearchManagerProvider(trimmed));
    final allTags =
        ref.watch(radioLoadTagsManagerProvider).value ?? const <Tag>[];
    final favTags = ref.watch(radioFavTagManagerProvider).value ?? const {};

    final matchingTags = [
      ...allTags.where(
        (t) =>
            favTags.contains(t.name) &&
            t.name.toLowerCase().contains(normalized),
      ),
      ...allTags.where(
        (t) =>
            !favTags.contains(t.name) &&
            t.name.toLowerCase().contains(normalized),
      ),
    ].take(4).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: A.tinySpacing,
      children: [
        for (final tag in matchingTags)
          ListTile(
            dense: true,
            leading: Icon(
              favTags.contains(tag.name)
                  ? context.icons.starFilled
                  : context.icons.star,
              size: A.iconSize,
            ),
            title: Text(tag.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(l10n.tags),
            onTap: () {
              onDismiss();
              ref
                  .read(routingManagerProvider.notifier)
                  .push(
                    pageId: PageIDs.radioTag(tag.name),
                    builder: (_) => RadioTagPage(tag: tag.name),
                  );
            },
          ),
        searchAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(A.smallSpacing),
            child: Center(child: Progress()),
          ),
          error: (_, _) => const SizedBox.shrink(),
          data: (stations) {
            final items = stations.take(6).toList();
            if (items.isEmpty && matchingTags.isEmpty) {
              return ListTile(
                dense: true,
                title: Text(
                  l10n.noStationFound,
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
                for (final station in items)
                  ListTile(
                    dense: true,
                    leading: AudioTileImage(
                      size: A.extraBigSpacing,
                      audio: station,
                    ),
                    title: Text(
                      station.title ?? l10n.station,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: station.tags?.isNotEmpty == true
                        ? Text(
                            station.tags!.take(3).join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : null,
                    trailing: IconButton(
                      tooltip: l10n.station,
                      icon: Icon(context.icons.info, size: A.iconSize),
                      onPressed: () {
                        onDismiss();
                        ref
                            .read(routingManagerProvider.notifier)
                            .push(
                              pageId: station.uuid!,
                              builder: (_) => StationPage(uuid: station.uuid!),
                            );
                      },
                    ),
                    onTap: () {
                      onDismiss();
                      ref
                          .read(playAnywhereManagerProvider.notifier)
                          .play(
                            PlayAnywhereParam(
                              pageId: station.uuid!,
                              audioPageType: AudioPageType.radio,
                            ),
                          );
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
