import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/global_keys.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../player/view/player_view.dart';
import '../full_window_mode_manager.dart';
import 'common_handlers_and_commands.dart';
import 'master_panel.dart';
import 'master_rail.dart';
import 'mobile_bottom_bar.dart';

class MasterDetailShell extends ConsumerWidget {
  const MasterDetailShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isInFullWindowMode = ref.watch(fullWindowModeManagerProvider);

    return _MasterDetailShellContent(
      isInFullWindowMode: isInFullWindowMode,
      onDismissFullWindowMode: () => ref
          .read(fullWindowModeManagerProvider.notifier)
          .setFullWindowMode(false),
      child: child,
    );
  }
}

class _MasterDetailShellContent extends ConsumerStatefulWidget {
  const _MasterDetailShellContent({
    required this.isInFullWindowMode,
    required this.onDismissFullWindowMode,
    required this.child,
  });

  final bool isInFullWindowMode;
  final VoidCallback onDismissFullWindowMode;
  final Widget child;

  @override
  ConsumerState<_MasterDetailShellContent> createState() =>
      _MasterDetailShellContentState();
}

class _MasterDetailShellContentState
    extends ConsumerState<_MasterDetailShellContent>
    with CommonHandlersAndCommandsMixin {
  @override
  void initState() {
    super.initState();
    callCommonCommands(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    registerCommonHandlers(context, ref);

    return PopScope(
      canPop: !widget.isInFullWindowMode,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (widget.isInFullWindowMode) {
          widget.onDismissFullWindowMode();
        }
      },
      child: Scaffold(
        drawerEnableOpenDragGesture: !isMobile,
        resizeToAvoidBottomInset: isMobile ? false : null,
        key: masterScaffoldKey,
        drawer: const _Drawer(),
        body: Stack(
          children: [
            Row(
              children: [
                if (context.showMasterPanel) ...[
                  if (isMobile) ...[
                    const Hero(tag: 'masterPanel', child: MasterRail()),
                    const Hero(
                      tag: 'masterPanelDivider',
                      child: Material(child: VerticalDivider(width: 1)),
                    ),
                  ] else ...[
                    const MasterPanel(),
                    const VerticalDivider(width: 1),
                  ],
                ],
                Expanded(
                  child: isMobile
                      ? MediaQuery.removePadding(
                          context: context,
                          removeLeft: context.showMasterPanel,
                          child: SafeArea(
                            left: false,
                            right: false,
                            bottom: false,
                            child: widget.child,
                          ),
                        )
                      : widget.child,
                ),
              ],
            ),
            if (widget.isInFullWindowMode)
              isMobile
                  ? GestureDetector(
                      onVerticalDragEnd: (details) {
                        if (details.primaryVelocity != null &&
                            details.primaryVelocity! > 150) {
                          widget.onDismissFullWindowMode();
                        }
                      },
                      child: const PlayerView.fullWindow(),
                    )
                  : const PlayerView.fullWindow(),
          ],
        ),
        bottomNavigationBar: isMobile
            ? ((!context.showMasterPanel && !widget.isInFullWindowMode)
                  ? const Hero(tag: 'bottomPlayer', child: MobileBottomBar())
                  : null)
            : const PlayerView.bottom(),
      ),
    );
  }
}

class _Drawer extends StatelessWidget {
  const _Drawer();

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    return Drawer(
      width: A.masterDetailSideBarWidth,
      child: Stack(
        children: [
          const SafeArea(top: false, child: MasterPanel()),
          Positioned(
            top: topPadding + A.smallestSpacing,
            right: A.smallestSpacing,
            child: IconButton(
              onPressed: masterScaffoldKey.currentState?.closeDrawer,
              icon: Icon(context.icons.close),
            ),
          ),
        ],
      ),
    );
  }
}
