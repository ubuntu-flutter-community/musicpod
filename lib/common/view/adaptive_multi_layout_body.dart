import 'package:flutter/material.dart';

import '../../extensions/platform_x.dart';
import '../theme/app_dimens.dart';
import 'header_bar.dart';
import 'sliver_audio_page_control_panel.dart';

const _trashHold = 900.0;
const _singleWidth = 300.0;

class AdaptiveMultiLayoutBody extends StatelessWidget {
  const AdaptiveMultiLayoutBody({
    super.key,
    required this.header,
    required this.sliverBody,
    required this.controlPanel,
    this.secondControlPanel,
    this.secondSliverControlPanel,
    this.trashHold = _trashHold,
    this.singleWidth = _singleWidth,
  });

  final Widget header;
  final Widget controlPanel;
  final Widget? secondControlPanel;
  final Widget? secondSliverControlPanel;
  final Widget Function(BoxConstraints constraints) sliverBody;
  final double trashHold;
  final double singleWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < trashHold) {
        return Center(
          child: _SingleLayout(
            header: header,
            sliverBody: SliverPadding(
              padding: EdgeInsets.only(
                left: constraints.maxWidth < A.masterDetailBreakPoint
                    ? 0
                    : A.largeSpacing,
                right: constraints.maxWidth < A.masterDetailBreakPoint
                    ? 0
                    : A.largeSpacing,
                bottom: A.largeSpacing,
              ),
              sliver: sliverBody(constraints),
            ),
            controlPanel: controlPanel,
            secondControlPanel: secondControlPanel,
            secondSliverControlPanel: secondSliverControlPanel,
          ),
        );
      } else {
        return _PanedLayout(
          singleWidth: singleWidth,
          header: header,
          controlPanel: controlPanel,
          sliverBody: sliverBody(constraints),
          secondControlPanel: secondControlPanel,
          secondSliverControlPanel: secondSliverControlPanel,
        );
      }
    },
  );
}

class _SingleLayout extends StatelessWidget {
  const _SingleLayout({
    required this.header,
    this.sliverBody,
    required this.controlPanel,
    this.secondControlPanel,
    this.secondSliverControlPanel,
  });

  final Widget? header;
  final Widget? controlPanel;
  final Widget? sliverBody;
  final Widget? secondControlPanel;
  final Widget? secondSliverControlPanel;

  @override
  Widget build(BuildContext context) => sliverBody != null
      ? CustomScrollView(
          slivers: [
            if (isMobile) const SliverHeaderBar(),
            if (header != null) SliverToBoxAdapter(child: header),
            if (controlPanel != null)
              SliverAudioPageControlPanel(controlPanel: controlPanel!),
            ?secondSliverControlPanel,
            ?sliverBody,
          ],
        )
      : Center(
          child: ListView(
            children: [?header, ?controlPanel, ?secondControlPanel],
          ),
        );
}

class _PanedLayout extends StatelessWidget {
  const _PanedLayout({
    this.header,
    required this.sliverBody,
    this.controlPanel,
    this.secondControlPanel,
    this.secondSliverControlPanel,
    required this.singleWidth,
  });

  final Widget? header;
  final Widget? controlPanel;
  final Widget sliverBody;
  final Widget? secondControlPanel;
  final Widget? secondSliverControlPanel;
  final double singleWidth;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        Flexible(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.only(
              top: 4 * A.largeSpacing,
              left: 3 * A.largeSpacing,
              bottom: A.largeSpacing,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: singleWidth),
              child: _SingleLayout(
                header: header,
                controlPanel: controlPanel,
                secondControlPanel: secondControlPanel,
                secondSliverControlPanel: secondSliverControlPanel,
              ),
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.only(
                  top: (3 * A.largeSpacing) + A.mediumSpacing,
                  right: 6 * A.largeSpacing,
                  bottom: A.largeSpacing,
                ),
                sliver: sliverBody,
              ),
            ],
          ),
        ),
      ],
    );

    if (!isMobile) return row;

    return Column(
      children: [
        const HeaderBar(),
        Expanded(child: row),
      ],
    );
  }
}
