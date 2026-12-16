import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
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
      appBar: const HeaderBar(),
      body: LayoutBuilder(
        builder: (context, constraints) => CustomScrollView(
          slivers: [
            SliverPadding(
              padding: kGridPadding.copyWith(bottom: A.smallSpacing),
              sliver: SliverToBoxAdapter(
                child: Wrap(
                  spacing: A.mediumSpacing,
                  runSpacing: A.smallSpacing,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${context.l10n.radio} · ${context.l10n.discover}',
                      style: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const DiscoverRadioFilterControls(),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: kGridPadding.copyWith(bottom: bottomPlayerPageGap),
              sliver: SliverDiscoverRadio(width: constraints.maxWidth),
            ),
          ],
        ),
      ),
    );
  }
}
