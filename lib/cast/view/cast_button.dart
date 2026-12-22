import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/icons.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/theme_data_x.dart';
import '../manager/cast_manager.dart';
import 'cast_device_modal.dart';

class CastButton extends ConsumerWidget {
  const CastButton({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeDevice = ref.watch(
      castManagerProvider.select((s) => s.activeDevice),
    );
    final isCasting = activeDevice != null;
    final l10n = context.l10n;

    return IconButton(
      isSelected: isCasting,
      tooltip: isCasting
          ? l10n.castingTo(activeDevice.name)
          : l10n.castToDevice,
      color: isCasting
          ? context.theme.contrastyPrimary
          : (color ?? context.colorScheme.onSurface),
      icon: Icon(isCasting ? Iconz.castConnected : Iconz.cast),
      onPressed: () {
        unawaited(ref.read(castManagerProvider.notifier).discoverDevices());
        unawaited(CastDeviceModal.show(context));
      },
    );
  }
}
