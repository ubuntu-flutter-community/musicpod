import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import 'scrollable_horizontal_bar.dart';

class CommonControlPanel extends StatelessWidget {
  const CommonControlPanel({
    super.key,
    required this.labels,
    required this.isSelected,
    required this.onSelected,
  });

  final List<Widget> labels;
  final List<bool> isSelected;
  final void Function(int index)? onSelected;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = isSelected.indexWhere((selected) => selected);
    return Align(
      alignment: Alignment.center,
      child: ScrollableHorizontalBar(
        shrinkWrap: true,
        showButtons: true,
        spacing: A.smallSpacing,
        selectedIndex: selectedIndex >= 0 ? selectedIndex : null,
        children: [
          for (var i = 0; i < labels.length; i++)
            ChoiceChip(
              showCheckmark: false,
              label: labels[i],
              selected: i < isSelected.length && isSelected[i],
              onSelected: onSelected == null ? null : (_) => onSelected!(i),
            ),
        ],
      ),
    );
  }
}
