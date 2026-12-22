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
      subtitle: activeDevice != null
          ? Text(l10n.castingTo(activeDevice.name))
          : null,
      showConfirm: activeDevice != null,
      confirmLabel: l10n.disconnectCast,
      onConfirm: activeDevice != null
          ? () => ref
                .read(castManagerProvider.notifier)
                .disconnect(resumeLocally: true)
          : null,
      content: _CastDeviceListContent(
        devices: castState.devices,
        activeDevice: activeDevice,
        isDiscovering: castState.isDiscovering,
        onRefresh: () =>
            ref.read(castManagerProvider.notifier).discoverDevices(),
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
    required this.onRefresh,
    required this.onSelectDevice,
  });

  final List<CastDevice> devices;
  final CastDevice? activeDevice;
  final bool isDiscovering;
  final VoidCallback onRefresh;
  final Future<void> Function(CastDevice) onSelectDevice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (isDiscovering)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox.square(
                    dimension: A.iconSize,
                    child: Progress(),
                  ),
                  const SizedBox(width: A.smallSpacing),
                  Text(l10n.searchingForDevices),
                ],
              )
            else
              const SizedBox.shrink(),
            IconButton(
              tooltip: l10n.refreshDevices,
              onPressed: isDiscovering ? null : onRefresh,
              icon: Icon(context.icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: A.smallSpacing),
        if (devices.isEmpty && !isDiscovering)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: A.defaultSpacing),
            child: Text(
              l10n.noCastDevicesFound,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxHeight: A.fullWindowPlayerImageSize,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: devices.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: A.tinySpacing),
              itemBuilder: (context, index) {
                final device = devices[index];
                final isSelected = device == activeDevice;
                return _CastDeviceTile(
                  device: device,
                  isSelected: isSelected,
                  onTap: () => onSelectDevice(device),
                );
              },
            ),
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
