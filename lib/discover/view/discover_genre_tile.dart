import 'package:flutter/material.dart';

import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/color_x.dart';

import '../../common/theme/app_colors.dart';

class DiscoverGenreTile extends StatelessWidget {
  const DiscoverGenreTile({
    super.key,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final String label;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final accentColor = AppColors.alphabetColor(label).scale(saturation: -0.15);
    final surfaceColor = context.theme.cardColor;

    return Material(
      color: surfaceColor,
      borderRadius: BorderRadius.circular(A.buttonRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Container(width: A.tinySpacing, color: accentColor),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: A.compactSpacing,
                  vertical: A.smallSpacing,
                ),
                child: Text(
                  label,
                  style: context.textTheme.labelLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsets.only(right: A.smallSpacing),
                child: trailing!,
              ),
          ],
        ),
      ),
    );
  }
}
