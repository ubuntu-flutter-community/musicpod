import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/header_bar.dart';
import '../../common/theme/app_layout.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../radio/view/radio_connect_mixin.dart';
import 'discover_radio_filter_controls.dart';
import 'sliver_discover_radio.dart';

class RadioDiscoverStationsPage extends ConsumerWidget with RadioConnectMixin {
  const RadioDiscoverStationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    registerRadioConnectHandler(context, ref);

    final titleWidget = Text(
      '${context.l10n.radio} · ${context.l10n.discover}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    const actions = [DiscoverRadioFilterControls()];

    return Scaffold(
      appBar: isMobile ? null : HeaderBar(title: titleWidget, actions: actions),
      body: CustomScrollView(
        slivers: [
          if (isMobile) SliverHeaderBar(title: titleWidget, actions: actions),
          const SliverPadding(
            padding: AppLayout.gridPadding,
            sliver: SliverDiscoverRadio(),
          ),
        ],
      ),
    );
  }
}
