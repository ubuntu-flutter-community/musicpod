import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:radio_browser_api/radio_browser_api.dart';

import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/icons.dart';
import '../../extensions/build_context_x.dart';
import '../../radio/manager/radio_fav_tag_manager.dart';
import '../../radio/manager/radio_load_tags_manager.dart';
import '../../radio/view/radio_tag_page.dart';
import 'discover_genre_tile.dart';
import 'discover_section_header.dart';

class SliverDiscoverRadioTags extends ConsumerWidget {
  const SliverDiscoverRadioTags({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final allTags =
        ref.watch(radioLoadTagsManagerProvider).value ?? const <Tag>[];
    final favTags = ref.watch(radioFavTagManagerProvider).value ?? const {};

    final tags = [
      ...allTags.where((t) => favTags.contains(t.name)),
      ...allTags.where((t) => !favTags.contains(t.name)),
    ].take(30).toList();

    if (tags.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    const rowCount = 3;
    const tileHeight = A.desktopButtonHeight;
    const gridHeight = rowCount * tileHeight + (rowCount - 1) * A.smallSpacing;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: DiscoverSectionHeader(title: '${l10n.radio} · ${l10n.tags}'),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: gridHeight,
            child: GridView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: tags.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: rowCount,
                mainAxisSpacing: A.smallSpacing,
                crossAxisSpacing: A.smallSpacing,
                mainAxisExtent: 170,
              ),
              itemBuilder: (context, index) {
                final tag = tags[index];
                final isFav = favTags.contains(tag.name);
                return DiscoverGenreTile(
                  label: tag.name,
                  trailing: isFav
                      ? Icon(Iconz.starFilled, size: A.tinyButtonIconSize)
                      : null,
                  onTap: () => ref
                      .read(routingManagerProvider.notifier)
                      .push(
                        pageId: 'radio-tag:${tag.name}',
                        builder: (_) => RadioTagPage(tag: tag.name),
                      ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
