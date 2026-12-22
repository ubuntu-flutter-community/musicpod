import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:radio_browser_api/radio_browser_api.dart';

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/scrollable_horizontal_bar.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/string_x.dart';
import '../../radio/manager/radio_fav_tag_manager.dart';
import '../../radio/manager/radio_load_tags_manager.dart';
import '../../radio/view/radio_tag_page.dart';
import 'discover_genre_tile.dart';
import 'discover_section_header.dart';
import 'radio_all_tags_page.dart';

const _curatedRadioTags = [
  'pop',
  'rock',
  'metal',
  'indie',
  'alternative',
  'jazz',
  'classical',
  'electronic',
  'techno',
  'house',
  'chillout',
  'ambient',
  'hiphop',
  'soul',
  'funk',
  'blues',
  'country',
  'reggae',
  'oldies',
  '80s',
  '90s',
  'news',
  'talk',
  'sports',
];

class SliverDiscoverRadioTags extends ConsumerWidget {
  const SliverDiscoverRadioTags({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final allTags =
        ref.watch(radioLoadTagsManagerProvider).value ?? const <Tag>[];
    final favTags = ref.watch(radioFavTagManagerProvider).value ?? const {};

    final availableTagNames = allTags.map((t) => t.name.toLowerCase()).toSet();
    final favTagsLower = favTags.map((t) => t.toLowerCase()).toSet();

    final tags = [
      ...favTags.where((t) => availableTagNames.contains(t.toLowerCase())),
      ..._curatedRadioTags.where(
        (t) => !favTagsLower.contains(t) && availableTagNames.contains(t),
      ),
    ];

    if (tags.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    const rowCount = 3;
    const tileHeight = A.desktopButtonHeight;
    const gridHeight = rowCount * tileHeight + (rowCount - 1) * A.smallSpacing;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: DiscoverSectionHeader(
            title: '${l10n.radio} · ${l10n.tags}',
            trailing: TextButton(
              onPressed: () => ref
                  .read(routingManagerProvider.notifier)
                  .push(
                    pageId: PageIDs.radioAllTags,
                    builder: (_) => const RadioAllTagsPage(),
                  ),
              child: Text(l10n.all),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: gridHeight,
            child: ScrollableHorizontalBar(
              scrollViewBuilder: (context, controller) => GridView.builder(
                controller: controller,
                scrollDirection: Axis.horizontal,
                itemCount: tags.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: rowCount,
                  mainAxisSpacing: A.smallSpacing,
                  crossAxisSpacing: A.smallSpacing,
                  mainAxisExtent: 170,
                ),
                itemBuilder: (context, index) {
                  final tagName = tags[index];
                  final isFav = favTagsLower.contains(tagName.toLowerCase());
                  return DiscoverGenreTile(
                    label: tagName.capitalized,
                    trailing: isFav
                        ? Icon(
                            context.icons.starFilled,
                            size: A.tinyButtonIconSize,
                          )
                        : null,
                    onTap: () => ref
                        .read(routingManagerProvider.notifier)
                        .push(
                          pageId: PageIDs.radioTag(tagName),
                          builder: (_) => RadioTagPage(tag: tagName),
                        ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
