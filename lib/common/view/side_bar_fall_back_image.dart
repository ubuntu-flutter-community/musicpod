import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/color_scheme_x.dart';
import '../../extensions/color_x.dart';
import '../theme/app_dimens.dart';

class SideBarFallBackImage extends StatelessWidget {
  const SideBarFallBackImage({
    super.key,
    required this.child,
    this.color,
    this.width,
    this.height,
  });

  final Widget child;
  final Color? color;
  final double? width, height;

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? context.theme.colorScheme.primary;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            baseColor.scale(lightness: 0.1).withValues(alpha: 0.4),
            baseColor.scale(lightness: 0.6).withValues(alpha: 0.4),
          ],
        ),
      ),
      width: width ?? A.sideBarImageSize,
      height: height ?? A.sideBarImageSize,
      child: Theme(
        data: context.theme.copyWith(
          iconTheme: context.theme.iconTheme.copyWith(
            color: baseColor.scale(
              lightness: context.theme.colorScheme.isLight ? -0.6 : -0.8,
              saturation: context.theme.colorScheme.isLight ? 0.0 : -0.8,
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}
