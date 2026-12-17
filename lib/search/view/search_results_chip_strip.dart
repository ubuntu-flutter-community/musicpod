import 'package:flutter/material.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/scrollable_horizontal_bar.dart';
import 'search_results_sub_header.dart';

class SearchResultsChipStrip extends StatelessWidget {
  const SearchResultsChipStrip({
    super.key,
    required this.title,
    required this.tiles,
  });

  final String title;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: A.largeSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SearchResultsSubHeader(title: title),
          SizedBox(
            height: A.desktopButtonHeight,
            child: ScrollableHorizontalBar(
              spacing: A.smallSpacing,
              children: [
                for (final tile in tiles)
                  SizedBox(width: A.searchResultChipWidth, child: tile),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
