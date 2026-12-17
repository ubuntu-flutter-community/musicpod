import 'package:flutter/material.dart';

import '../../common/data/audio.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/icons.dart';
import '../../common/view/scrollable_horizontal_bar.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/string_x.dart';
import '../data/radio_station_filter.dart';

class RadioStationFilterBar extends StatelessWidget {
  const RadioStationFilterBar({
    super.key,
    required this.stations,
    required this.filter,
    required this.onChanged,
  });

  final List<Audio> stations;
  final RadioStationFilter filter;
  final void Function(RadioStationFilter filter) onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bitRates = RadioStationFilter.availableBitRates(stations);
    final codecs = RadioStationFilter.availableCodecs(stations);
    final languages = RadioStationFilter.availableLanguages(stations);
    final tags = RadioStationFilter.availableTags(stations);

    String sortLabel(RadioStationSort sort) => switch (sort) {
      RadioStationSort.clicks => l10n.clicks.capitalized,
      RadioStationSort.quality => l10n.quality,
      RadioStationSort.name => l10n.name,
    };

    const itemHeight = A.titleBarItemHeight;

    return SizedBox(
      height: itemHeight,
      child: Row(
        spacing: A.smallSpacing,
        children: [
          if (filter.isActive)
            IconButton(
              tooltip: l10n.reset,
              style: IconButton.styleFrom(
                backgroundColor: context.colorScheme.surfaceContainerHighest,
                foregroundColor: context.colorScheme.onSurfaceVariant,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: const Size.square(itemHeight),
                fixedSize: const Size.square(itemHeight),
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
              ),
              iconSize: A.iconSize,
              icon: Icon(Iconz.close),
              onPressed: () => onChanged(RadioStationFilter(sort: filter.sort)),
            ),
          Expanded(
            child: ScrollableHorizontalBar(
              spacing: A.smallSpacing,
              chevronSize: itemHeight,
              children: [
                _FilterMenuChip<RadioStationSort>(
                  icon: Iconz.descending,
                  label: sortLabel(filter.sort),
                  selected: filter.sort != RadioStationSort.clicks,
                  items: [
                    for (final sort in RadioStationSort.values)
                      PopupMenuItem(value: sort, child: Text(sortLabel(sort))),
                  ],
                  onSelected: (sort) => onChanged(filter.copyWith(sort: sort)),
                ),
                if (bitRates.isNotEmpty)
                  _FilterMenuChip<int>(
                    label: filter.minBitRate == null
                        ? l10n.quality
                        : '≥ ${filter.minBitRate} kbps',
                    selected: filter.minBitRate != null,
                    items: [
                      PopupMenuItem(value: 0, child: Text(l10n.all)),
                      for (final rate in bitRates)
                        PopupMenuItem(value: rate, child: Text('≥ $rate kbps')),
                    ],
                    onSelected: (rate) => onChanged(
                      rate == 0
                          ? filter.copyWith(clearMinBitRate: true)
                          : filter.copyWith(minBitRate: rate),
                    ),
                  ),
                if (codecs.length > 1)
                  _FilterMenuChip<String>(
                    label: filter.codec ?? l10n.codec,
                    selected: filter.codec != null,
                    items: [
                      PopupMenuItem(value: '', child: Text(l10n.all)),
                      for (final codec in codecs)
                        PopupMenuItem(value: codec, child: Text(codec)),
                    ],
                    onSelected: (codec) => onChanged(
                      codec.isEmpty
                          ? filter.copyWith(clearCodec: true)
                          : filter.copyWith(codec: codec),
                    ),
                  ),
                if (languages.length > 1)
                  _FilterMenuChip<String>(
                    icon: Iconz.globe,
                    label: filter.language?.capitalized ?? l10n.language,
                    selected: filter.language != null,
                    items: [
                      PopupMenuItem(value: '', child: Text(l10n.all)),
                      for (final lang in languages)
                        PopupMenuItem(
                          value: lang,
                          child: Text(lang.capitalized),
                        ),
                    ],
                    onSelected: (lang) => onChanged(
                      lang.isEmpty
                          ? filter.copyWith(clearLanguage: true)
                          : filter.copyWith(language: lang),
                    ),
                  ),
                if (tags.length > 1)
                  _FilterMenuChip<String>(
                    label: filter.tag?.capitalized ?? l10n.tags,
                    selected: filter.tag != null,
                    items: [
                      PopupMenuItem(value: '', child: Text(l10n.all)),
                      for (final tag in tags)
                        PopupMenuItem(value: tag, child: Text(tag.capitalized)),
                    ],
                    onSelected: (tag) => onChanged(
                      tag.isEmpty
                          ? filter.copyWith(clearTag: true)
                          : filter.copyWith(tag: tag),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterMenuChip<T> extends StatelessWidget {
  const _FilterMenuChip({
    this.icon,
    required this.label,
    required this.selected,
    required this.items,
    required this.onSelected,
  });

  final IconData? icon;
  final String label;
  final bool selected;
  final List<PopupMenuEntry<T>> items;
  final void Function(T value) onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final chipShape =
        context.theme.chipTheme.shape ??
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(A.buttonRadius),
        );

    return SizedBox(
      height: A.titleBarItemHeight,
      child: Material(
        type: MaterialType.transparency,
        shape: chipShape,
        clipBehavior: Clip.antiAlias,
        child: PopupMenuButton<T>(
          onSelected: onSelected,
          itemBuilder: (_) => items,
          child: IgnorePointer(
            child: FilterChip(
              shape: chipShape,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: A.smallSpacing),
              labelPadding: const EdgeInsets.symmetric(
                horizontal: A.tinySpacing,
              ),
              selected: selected,
              showCheckmark: false,
              avatar: icon == null
                  ? null
                  : Icon(icon, size: A.tinyButtonIconSize),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: A.tinySpacing,
                children: [
                  Text(label),
                  Icon(
                    Iconz.dropdown,
                    size: A.iconSize,
                    color: selected
                        ? colorScheme.onSecondaryContainer
                        : colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );
  }
}
