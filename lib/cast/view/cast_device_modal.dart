import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/adaptive_modal.dart';
import '../../common/view/progress.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/theme_data_x.dart';
import '../data/cast_device.dart';
import '../manager/cast_manager.dart';

class CastDeviceModal {
  const CastDeviceModal._();

  static Future<void> show(BuildContext context) {
    return AdaptiveModal.show<void>(
      context: context,
      builder: (context, asBottomSheet) =>
          _CastDeviceModalBody(presentAsBottomSheet: asBottomSheet),
    );
  }
}

class _CastDeviceModalBody extends ConsumerWidget {
  const _CastDeviceModalBody({required this.presentAsBottomSheet});

  final bool presentAsBottomSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final castState = ref.watch(castManagerProvider);
    final activeDevice = castState.activeDevice;

    return AdaptiveModal<void>(
      presentAsBottomSheet: presentAsBottomSheet,
      headerIconData: activeDevice != null
          ? context.icons.castConnected
          : context.icons.cast,
      title: Text(l10n.castToDevice),
      showConfirm: activeDevice != null,
      confirmLabel: l10n.disconnectCast,
      onConfirm: activeDevice != null
          ? () => ref
                .read(castManagerProvider.notifier)
                .disconnect(resumeLocally: true)
          : null,
      additionalActions: [
        OutlinedButton.icon(
          label: Text(l10n.refreshDevices),
          onPressed: castState.isDiscovering
              ? null
              : ref.read(castManagerProvider.notifier).discoverDevices,
          icon: castState.isDiscovering
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: Progress(strokeWidth: 2),
                )
              : Icon(context.icons.refresh),
        ),
      ],
      content: _CastDeviceListContent(
        devices: castState.devices,
        activeDevice: activeDevice,
        isDiscovering: castState.isDiscovering,
        onSelectDevice: (device) async {
          await ref.read(castManagerProvider.notifier).connect(device);
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }
}

class _CastDeviceListContent extends StatelessWidget {
  const _CastDeviceListContent({
    required this.devices,
    required this.activeDevice,
    required this.isDiscovering,
    required this.onSelectDevice,
  });

  final List<CastDevice> devices;
  final CastDevice? activeDevice;
  final bool isDiscovering;
  final Future<void> Function(CastDevice) onSelectDevice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final orderedDevices = activeDevice == null
        ? devices
        : [activeDevice!, ...devices.where((d) => d != activeDevice)];

    if (orderedDevices.isEmpty && !isDiscovering) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: A.defaultSpacing),
        child: Text(
          l10n.noCastDevicesFound,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: A.tinySpacing,
      children: [
        for (final device in orderedDevices)
          _CastDeviceTile(
            device: device,
            isSelected: device == activeDevice,
            onTap: () => onSelectDevice(device),
          ),
      ],
    );
  }
}

class _CastDeviceTile extends StatelessWidget {
  const _CastDeviceTile({
    required this.device,
    required this.isSelected,
    required this.onTap,
  });

  final CastDevice device;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = [
      if (device.manufacturer != null && device.manufacturer!.isNotEmpty)
        device.manufacturer!,
      if (device.modelName != null && device.modelName!.isNotEmpty)
        device.modelName!,
    ];

    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(A.buttonRadius),
      ),
      selected: isSelected,
      leading: Icon(
        isSelected ? context.icons.castConnected : context.icons.cast,
        color: isSelected ? context.theme.contrastyPrimary : null,
      ),
      title: Text(device.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: subtitleParts.isNotEmpty
          ? Text(
              subtitleParts.join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          : null,
      trailing: isSelected
          ? Icon(context.icons.check, color: context.theme.contrastyPrimary)
          : null,
      onTap: onTap,
    );
  }
}
