import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:radio_browser_api/radio_browser_api.dart';

import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/header_bar.dart';
import '../../common/view/icons.dart';
import '../../common/view/no_search_result_page.dart';
import '../../common/view/progress.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/string_x.dart';
import '../../radio/manager/radio_fav_tag_manager.dart';
import '../../radio/manager/radio_load_tags_manager.dart';
import '../../radio/view/radio_tag_page.dart';
import 'discover_genre_tile.dart';

class RadioAllTagsPage extends ConsumerStatefulWidget {
  const RadioAllTagsPage({super.key});

  @override
  ConsumerState<RadioAllTagsPage> createState() => _RadioAllTagsPageState();
}

class _RadioAllTagsPageState extends ConsumerState<RadioAllTagsPage> {
  final TextEditingController _filterController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.theme;
    final useYaruTheme = context.isYaruTheme;
    final tagsAsync = ref.watch(radioLoadTagsManagerProvider);
    final favTags = ref.watch(radioFavTagManagerProvider).value ?? const {};
    final favTagsLower = favTags.map((t) => t.toLowerCase()).toSet();

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(A.buttonRadius),
      borderSide: BorderSide(color: theme.dividerColor),
    );

    return Scaffold(
      appBar: const HeaderBar(),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: kGridPadding.copyWith(bottom: A.smallSpacing),
            sliver: SliverToBoxAdapter(
              child: Wrap(
                spacing: A.mediumSpacing,
                runSpacing: A.smallSpacing,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${l10n.radio} · ${l10n.tags}',
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(
                    width: A.filterInputWidth,
                    height: getInputHeight(),
                    child: TextField(
                      controller: _filterController,
                      style: useYaruTheme ? theme.textTheme.bodyMedium : null,
                      textAlignVertical: TextAlignVertical.center,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: useYaruTheme
                          ? createYaruDecoration(
                              theme: theme,
                              hintText: '${l10n.search}: ${l10n.tags}',
                              border: inputBorder,
                              prefixIcon: Icon(Iconz.search, size: A.iconSize),
                              suffixIcon: _query.isEmpty
                                  ? null
                                  : IconButton(
                                      padding: EdgeInsets.zero,
                                      visualDensity: VisualDensity.compact,
                                      icon: Icon(Iconz.close),
                                      onPressed: () {
                                        _filterController.clear();
                                        setState(() => _query = '');
                                      },
                                    ),
                            )
                          : createMaterialDecoration(
                              colorScheme: theme.colorScheme,
                              hintText: '${l10n.search}: ${l10n.tags}',
                              border: inputBorder,
                              isDense: true,
                              prefixIcon: Icon(Iconz.search, size: A.iconSize),
                              suffixIcon: _query.isEmpty
                                  ? null
                                  : IconButton(
                                      padding: EdgeInsets.zero,
                                      visualDensity: VisualDensity.compact,
                                      icon: Icon(Iconz.close),
                                      onPressed: () {
                                        _filterController.clear();
                                        setState(() => _query = '');
                                      },
                                    ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: kGridPadding.copyWith(bottom: bottomPlayerPageGap),
            sliver: tagsAsync.when(
              loading: () => const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Progress()),
              ),
              error: (_, _) =>
                  SliverNoSearchResultPage(message: Text(l10n.nothingFound)),
              data: (allTags) {
                final normalized = _query.trim().toLowerCase();
                final filtered = <Tag>[
                  ...allTags.where(
                    (t) =>
                        favTagsLower.contains(t.name.toLowerCase()) &&
                        (normalized.isEmpty ||
                            t.name.toLowerCase().contains(normalized)),
                  ),
                  ...allTags.where(
                    (t) =>
                        !favTagsLower.contains(t.name.toLowerCase()) &&
                        (normalized.isEmpty ||
                            t.name.toLowerCase().contains(normalized)),
                  ),
                ];

                if (filtered.isEmpty) {
                  return SliverNoSearchResultPage(
                    message: Text(l10n.nothingFound),
                  );
                }

                return SliverGrid.builder(
                  itemCount: filtered.length,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: A.desktopButtonHeight,
                    mainAxisSpacing: A.smallSpacing,
                    crossAxisSpacing: A.smallSpacing,
                  ),
                  itemBuilder: (context, index) {
                    final tag = filtered[index];
                    final isFav = favTagsLower.contains(tag.name.toLowerCase());
                    return DiscoverGenreTile(
                      label: tag.name.capitalized,
                      trailing: IconButton(
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          isFav ? Iconz.starFilled : Iconz.star,
                          size: A.tinyButtonIconSize,
                        ),
                        onPressed: () => ref
                            .read(radioFavTagManagerProvider.notifier)
                            .toggleFavRadioTag(tag.name),
                      ),
                      onTap: () => ref
                          .read(routingManagerProvider.notifier)
                          .push(
                            pageId: 'radio-tag:${tag.name.toLowerCase()}',
                            builder: (_) => RadioTagPage(tag: tag.name),
                          ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
