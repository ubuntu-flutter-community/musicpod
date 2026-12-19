import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/header_bar.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
import '../../radio/view/radio_connect_mixin.dart';
import 'discover_radio_filter_controls.dart';
import 'sliver_discover_radio.dart';

class RadioDiscoverStationsPage extends ConsumerWidget with RadioConnectMixin {
  const RadioDiscoverStationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    registerRadioConnectHandler(context, ref);

    return Scaffold(
      appBar: HeaderBar(
        title: Text(
          '${context.l10n.radio} · ${context.l10n.discover}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: const [DiscoverRadioFilterControls()],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: kGridPadding.copyWith(bottom: bottomPlayerPageGap),
            sliver: const SliverDiscoverRadio(),
          ),
        ],
      ),
    );
  }
}
