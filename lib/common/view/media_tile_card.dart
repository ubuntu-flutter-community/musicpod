import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/theme_data_x.dart';
import '../theme/app_dimens.dart';

class MediaTileCard extends StatelessWidget {
  const MediaTileCard({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.extraSubtitle,
    this.trailing,
    this.selected = false,
    this.onTap,
  });

  final Widget leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? extraSubtitle;
  final Widget? trailing;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colorScheme = context.colorScheme;
    final titleStyle = context.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
      color: selected ? theme.contrastyPrimary : colorScheme.onSurface,
    );
    final subtitleStyle = context.textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return Material(
      color: selected
          ? colorScheme.onSurface.withValues(alpha: 0.08)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(A.buttonRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: A.mediaTileCardHeight),
          child: Padding(
            padding: const EdgeInsets.only(right: A.tinySpacing),
            child: Row(
              spacing: A.compactSpacing,
              children: [
                SizedBox.square(
                  dimension: A.mediaTileImageSize,
                  child: AspectRatio(aspectRatio: 1, child: leading),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DefaultTextStyle.merge(
                        style: titleStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        child: title,
                      ),
                      if (subtitle != null)
                        DefaultTextStyle.merge(
                          style: subtitleStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          child: subtitle!,
                        ),
                      if (extraSubtitle != null)
                        DefaultTextStyle.merge(
                          style: subtitleStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          child: extraSubtitle!,
                        ),
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
