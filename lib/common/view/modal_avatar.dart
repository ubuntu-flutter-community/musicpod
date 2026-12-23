import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/color_scheme_x.dart';
import 'adaptive_modal.dart';

class ModalAvatar extends StatelessWidget {
  const ModalAvatar({
    super.key,
    required this.type,
    this.icon,
    this.iconData,
    this.avatarRadius = 24,
    this.iconSize,
  });

  const ModalAvatar.info({
    super.key,
    this.icon,
    this.iconData,
    this.avatarRadius = 24,
    this.iconSize,
  }) : type = ModalLevel.info;

  const ModalAvatar.warning({
    super.key,
    this.icon,
    this.iconData,
    this.avatarRadius = 24,
    this.iconSize,
  }) : type = ModalLevel.warning;

  const ModalAvatar.error({
    super.key,
    this.icon,
    this.iconData,
    this.avatarRadius = 24,
    this.iconSize,
  }) : type = ModalLevel.error;

  const ModalAvatar.success({
    super.key,
    this.icon,
    this.iconData,
    this.avatarRadius = 24,
    this.iconSize,
  }) : type = ModalLevel.success;

  const ModalAvatar.neutral({
    super.key,
    this.icon,
    this.iconData,
    this.avatarRadius = 24,
    this.iconSize,
  }) : type = ModalLevel.neutral;

  final ModalLevel type;
  final Widget? icon;
  final IconData? iconData;
  final double avatarRadius;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final color = type.getColor(context.colorScheme);

    return CircleAvatar(
      radius: avatarRadius,
      backgroundColor: switch (type) {
        ModalLevel.warning => context.colorScheme.warning,
        ModalLevel.error => context.colorScheme.error,
        ModalLevel.info => context.colorScheme.primary,
        ModalLevel.success => context.colorScheme.success,
        ModalLevel.neutral => context.colorScheme.surface,
      },
      child:
          icon ??
          (iconData != null ? Icon(iconData, color: color) : null) ??
          switch (type) {
            ModalLevel.warning => Icon(
              context.icons.warning,
              color: color,
              size: iconSize,
            ),
            ModalLevel.error => Icon(
              context.icons.warning,
              color: color,
              size: iconSize,
            ),
            ModalLevel.info => Icon(
              context.icons.info,
              color: color,
              size: iconSize,
            ),
            ModalLevel.success => Icon(
              context.icons.check,
              color: color,
              size: iconSize,
            ),
            ModalLevel.neutral => Icon(
              context.icons.info,
              color: color,
              size: iconSize,
            ),
          },
    );
  }
}
