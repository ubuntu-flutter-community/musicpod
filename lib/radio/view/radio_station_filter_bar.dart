import 'package:flutter/material.dart';

import '../../common/data/audio.dart';
import '../../common/theme/app_dimens.dart';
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

    return Row(
      spacing: A.smallSpacing,
      children: [
        if (filter.isActive)
          IconButton(
            tooltip: l10n.reset,
            style: IconButton.styleFrom(
              backgroundColor: context.colorScheme.inverseSurface,
              foregroundColor: context.colorScheme.onInverseSurface,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              minimumSize: const Size.square(itemHeight),
              fixedSize: const Size.square(itemHeight),
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(A.buttonRadius),
              ),
            ),
            iconSize: A.iconSize,
            icon: Icon(context.icons.close),
            onPressed: () => onChanged(RadioStationFilter(sort: filter.sort)),
          ),
        Expanded(
          child: ScrollableHorizontalBar(
            showButtons: true,
            spacing: A.smallSpacing,
            chevronSize: itemHeight,
            children: [
              _FilterMenuChip<RadioStationSort>(
                icon: context.icons.descending,
                label: sortLabel(filter.sort),
                selected: filter.sort != RadioStationSort.clicks,
                entries: [
                  for (final sort in RadioStationSort.values)
                    (value: sort, label: sortLabel(sort)),
                ],
                onSelected: (sort) => onChanged(filter.copyWith(sort: sort)),
              ),
              if (bitRates.isNotEmpty)
                _FilterMenuChip<int>(
                  label: filter.minBitRate == null
                      ? l10n.quality
                      : '≥ ${filter.minBitRate} kbps',
                  selected: filter.minBitRate != null,
                  entries: [
                    (value: 0, label: l10n.all),
                    for (final rate in bitRates)
                      (value: rate, label: '≥ $rate kbps'),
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
                  entries: [
                    (value: '', label: l10n.all),
                    for (final codec in codecs) (value: codec, label: codec),
                  ],
                  onSelected: (codec) => onChanged(
                    codec.isEmpty
                        ? filter.copyWith(clearCodec: true)
                        : filter.copyWith(codec: codec),
                  ),
                ),
              if (languages.length > 1)
                _FilterMenuChip<String>(
                  icon: context.icons.globe,
                  label: filter.language?.capitalized ?? l10n.language,
                  selected: filter.language != null,
                  entries: [
                    (value: '', label: l10n.all),
                    for (final lang in languages)
                      (value: lang, label: lang.capitalized),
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
                  entries: [
                    (value: '', label: l10n.all),
                    for (final tag in tags)
                      (value: tag, label: tag.capitalized),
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
    );
  }
}

class _FilterMenuChip<T> extends StatelessWidget {
  const _FilterMenuChip({
    this.icon,
    required this.label,
    required this.selected,
    required this.entries,
    required this.onSelected,
  });

  final IconData? icon;
  final String label;
  final bool selected;
  final List<({T value, String label})> entries;
  final void Function(T value) onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    final selectedIconColor = context.isYaruTheme
        ? colorScheme.onSecondaryContainer
        : colorScheme.onInverseSurface;

    return MenuAnchor(
      menuChildren: [
        for (final entry in entries)
          MenuItemButton(
            onPressed: () => onSelected(entry.value),
            child: Text(entry.label),
          ),
      ],
      builder: (context, controller, _) => FilterChip(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        elevation: 0,
        pressElevation: 0,
        selected: selected,
        showCheckmark: false,
        avatar: icon == null
            ? null
            : Icon(
                icon,
                size: A.tinyButtonIconSize,
                color: selected
                    ? selectedIconColor
                    : colorScheme.onSurfaceVariant,
              ),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: A.tinySpacing,
          children: [
            Text(
              label,
              style: selected
                  ? TextStyle(
                      color: selectedIconColor,
                      fontWeight: FontWeight.w500,
                    )
                  : null,
            ),
            Icon(
              context.icons.dropdown,
              size: A.iconSize,
              color: selected
                  ? selectedIconColor
                  : colorScheme.onSurfaceVariant,
            ),
          ],
        ),
        onSelected: (_) =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
