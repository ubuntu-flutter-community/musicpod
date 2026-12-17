import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:radio_browser_api/radio_browser_api.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/icons.dart';
import '../../common/view/theme.dart';
import '../../extensions/build_context_x.dart';
import '../manager/radio_discover_manager.dart';
import '../manager/radio_fav_tag_manager.dart';
import '../manager/radio_load_tags_manager.dart';

class RadioDiscoverTagPicker extends ConsumerWidget {
  const RadioDiscoverTagPicker({super.key, this.width, this.border});

  final double? width;
  final OutlineInputBorder? border;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final useYaruTheme = context.isYaruTheme;
    final selectedTag = ref.watch(
      radioDiscoverFilterManagerProvider.select((f) => f.tag),
    );
    final tags = ref.watch(radioLoadTagsManagerProvider).value ?? const <Tag>[];
    final favTags = ref.watch(radioFavTagManagerProvider).value ?? const {};

    final sortedTags = [
      ...tags.where((t) => favTags.contains(t.name)),
      ...tags.where((t) => !favTags.contains(t.name)),
    ];

    return SizedBox(
      height: getInputHeight(),
      width: width,
      child: LayoutBuilder(
        builder: (context, constraints) => Autocomplete<Tag>(
          key: ValueKey(selectedTag?.name),
          initialValue: TextEditingValue(text: selectedTag?.name ?? ''),
          displayStringForOption: (option) => option.name,
          optionsBuilder: (textEditingValue) {
            final query = textEditingValue.text.trim().toLowerCase();
            if (query.isEmpty) return sortedTags.take(50);
            return sortedTags
                .where((t) => t.name.toLowerCase().contains(query))
                .take(50);
          },
          onSelected: (tag) =>
              ref.read(radioDiscoverFilterManagerProvider.notifier).setTag(tag),
          fieldViewBuilder:
              (context, textEditingController, focusNode, onFieldSubmitted) {
                final hintText = '${context.l10n.search}: ${context.l10n.tags}';
                return TextField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  maxLines: 1,
                  style: useYaruTheme ? theme.textTheme.bodyMedium : null,
                  textAlignVertical: useYaruTheme
                      ? TextAlignVertical.center
                      : null,
                  cursorWidth: useYaruTheme ? 1 : 2.0,
                  onSubmitted: (value) {
                    final trimmed = value.trim().toLowerCase();
                    if (trimmed.isNotEmpty) {
                      ref
                          .read(radioDiscoverFilterManagerProvider.notifier)
                          .setTag(Tag(name: trimmed, stationCount: 0));
                    } else {
                      onFieldSubmitted();
                    }
                  },
                  decoration: useYaruTheme
                      ? createYaruDecoration(
                          theme: theme,
                          hintText: hintText,
                          border: border,
                        )
                      : createMaterialDecoration(
                          colorScheme: theme.colorScheme,
                          hintText: hintText,
                          border: border,
                        ),
                );
              },
          optionsViewBuilder: (context, onSelected, options) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: constraints.maxWidth,
              height: (options.length * 48.0).clamp(48.0, 320.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(A.inputDecorationRadius),
                child: Material(
                  color: theme.popupMenuTheme.color,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      A.inputDecorationRadius,
                    ),
                    side: BorderSide(color: theme.dividerColor),
                  ),
                  elevation: 1,
                  child: ListView.builder(
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final tag = options.elementAt(index);
                      final isFav = favTags.contains(tag.name);
                      return ListTile(
                        dense: true,
                        onTap: () => onSelected(tag),
                        title: Text(
                          tag.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: Icon(isFav ? Iconz.starFilled : Iconz.star),
                          onPressed: () => ref
                              .read(radioFavTagManagerProvider.notifier)
                              .toggleFavRadioTag(tag.name),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
