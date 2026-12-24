import 'package:flutter/material.dart';

import '../../extensions/platform_x.dart';
import '../theme/app_dimens.dart';
import '../theme/app_layout.dart';
import 'sliver_filter_app_bar.dart';

class DefaultPageBody extends StatelessWidget {
  const DefaultPageBody({
    super.key,
    required this.controlPanel,
    required this.sliverContentBuilder,
    this.sliverAppBar,
    this.onStretchTrigger,
    this.controlPanelSuffix,
    this.onNotification,
  });

  final Widget controlPanel;
  final Widget? controlPanelSuffix;
  final Widget? sliverAppBar;

  final Widget Function(BuildContext context, BoxConstraints constraints)
  sliverContentBuilder;
  final Future<void> Function()? onStretchTrigger;
  final bool Function(ScrollNotification event)? onNotification;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => NotificationListener(
      onNotification: onNotification,
      child: CustomScrollView(
        slivers: [
          if (sliverAppBar != null) sliverAppBar!,
          SliverFilterAppBar(
            padding: AppLayout.gridPadding.copyWith(
              bottom: A.mediumSpacing,
              top: isMobile ? A.mediumSpacing : 0,
            ),

            title: controlPanel,
            actions: [
              if (controlPanelSuffix != null) ...[
                controlPanelSuffix!,
                const SizedBox(width: A.smallestSpacing),
              ],
            ],
            onStretchTrigger: onStretchTrigger,
          ),
          SliverPadding(
            padding: AppLayout.gridPadding,
            sliver: sliverContentBuilder(context, constraints),
          ),
        ],
      ),
    ),
  );
}
