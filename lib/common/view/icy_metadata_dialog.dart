import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../player/data/icy_meta_data.dart';
import '../theme/app_dimens.dart';
import 'modals.dart';
import 'safe_network_image.dart';
import 'stream_provider_share_button.dart';
import 'ui_constants.dart';
import '../../extensions/build_context_x.dart';

class IcyMetadataDialog extends StatelessWidget {
  const IcyMetadataDialog({
    super.key,
    this.image,
    required this.icyMetaData,
    required ModalMode mode,
  }) : _mode = mode;

  const IcyMetadataDialog.dialog({
    super.key,
    this.image,
    required this.icyMetaData,
  }) : _mode = ModalMode.dialog;

  const IcyMetadataDialog.bottomSheet({
    super.key,
    this.image,
    required this.icyMetaData,
  }) : _mode = ModalMode.bottomSheet;

  final String? image;
  final IcyMetaData icyMetaData;
  final ModalMode _mode;

  @override
  Widget build(BuildContext context) {
    final children = [
      if (image != null)
        if (_mode == ModalMode.dialog)
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(A.containerRadius),
              topRight: Radius.circular(A.containerRadius),
            ),
            child: SizedBox(
              width: 250,
              child: SafeNetworkImage(
                errorWidget: Icon(context.icons.imageMissing),
                fit: BoxFit.fitHeight,
                url: image!,
              ),
            ),
          )
        else
          ListTile(
            title: Text(icyMetaData.icyTitle),
            subtitle: Text(icyMetaData.icyName),
            leading: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(kAudioTrackWidth / 10),
                topRight: Radius.circular(kAudioTrackWidth / 10),
              ),
              child: Icon(context.icons.radio),
            ),
          ),
      Padding(
        padding: EdgeInsets.only(
          left: 8,
          right: 8,
          top: _mode == ModalMode.dialog ? 8 : 4,
        ),
        child: StreamProviderRow(text: icyMetaData.icyTitle),
      ),
      ...icyMetaData
          .toMap()
          .entries
          .map(
            (e) => ListTile(
              onTap: switch (e.key) {
                'icy-url' => () => launchUrl(Uri.parse(e.value)),
                _ => null,
              },
              dense: true,
              title: Text(e.key),
              subtitle: Text(e.value),
            ),
          )
          .toList()
          .reversed,
    ];

    return switch (_mode) {
      ModalMode.dialog => SimpleDialog(
        titlePadding: EdgeInsets.zero,
        contentPadding: const EdgeInsets.only(bottom: 10),
        children: children,
      ),
      ModalMode.bottomSheet => BottomSheet(
        enableDrag: false,
        onClosing: () {},
        builder: (context) =>
            SizedBox(height: 800, child: Column(children: children)),
      ),
    };
  }
}
