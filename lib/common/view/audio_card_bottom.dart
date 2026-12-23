import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/color_x.dart';
import '../../extensions/theme_data_x.dart';
import '../theme/app_dimens.dart';

import '../theme/app_layout.dart';

class AudioCardBottom extends StatelessWidget {
  const AudioCardBottom({
    super.key,
    this.text,
    this.maxLines = 2,
    this.style,
    this.child,
  });

  final String? text;
  final Widget? child;
  final int maxLines;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final light = theme.isLight;

    final textStyle =
        style ??
        theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.9),
        ) ??
        TextStyle(
          fontSize: 14,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.9),
        );
    return SizedBox(
      width: AppLayout.audioCardDimension,
      height: A.audioCardBottomHeight,
      child: Tooltip(
        message: text ?? '',
        child: Container(
          width: AppLayout.audioCardDimension,
          margin: const EdgeInsets.all(1),
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
          child: child != null
              ? DefaultTextStyle(
                  style: textStyle,
                  child: child!,
                  textAlign: TextAlign.center,
                )
              : (text == null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: Shimmer.fromColors(
                          baseColor: theme.cardColor,
                          highlightColor: light
                              ? theme.cardColor.scale(lightness: -0.1)
                              : theme.cardColor.scale(lightness: 0.05),
                          child: Container(color: theme.cardColor),
                        ),
                      )
                    : Text(
                        text ?? '',
                        style: textStyle,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        maxLines: maxLines,
                      )),
        ),
      ),
    );
  }
}
