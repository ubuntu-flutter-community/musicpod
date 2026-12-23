import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/audio_page_type.dart';
import '../../common/view/global_keys.dart';
import '../../common/view/progress.dart';
import '../../common/view/spaced_divider.dart';
import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/color_scheme_x.dart';
import '../../extensions/color_x.dart';
import '../../player/manager/play_pause_manager.dart';
import '../../player/manager/queue_manager.dart';
import '../data/play_anywhere_param.dart';
import '../page_ids.dart';
import '../play_anywhere_manager.dart';
import '../app_router.dart';
import 'master_item.dart';

class MasterTile extends ConsumerWidget {
  const MasterTile({
    super.key,
    required this.item,
    required this.selectedPageId,
  });

  final MasterItem item;
  final String? selectedPageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _MasterTile(
    key: ValueKey(item.pageId),
    audioPageType: item.audioPageType,
    onTap: () {
      final router = ref.read(routerProvider);
      if (PageIDs.permanent.contains(item.pageId)) {
        router.go(item.location);
      } else {
        router.pushUnique(item.location);
      }
    },
    pageId: item.pageId,
    leading: item.iconBuilder(selectedPageId == item.pageId),
    title: item.titleBuilder(context),
    subtitle: item.subtitleBuilder?.call(context),
    selected: selectedPageId == item.pageId,
  );
}

class _MasterTile extends StatelessWidget {
  const _MasterTile({
    super.key,
    this.selected,
    this.leading,
    required this.title,
    this.subtitle,
    required this.pageId,
    required this.onTap,
    required this.audioPageType,
  });

  final bool? selected;
  final Widget? leading;
  final Widget? title;
  final Widget? subtitle;
  final String pageId;
  final void Function() onTap;
  final AudioPageType audioPageType;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final masterTile = ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.buttonRadius),
      ),
      title: _titleStyle(title, theme.textTheme.bodyMedium?.color),
      onTap: () {
        masterScaffoldKey.currentState
          ?..closeEndDrawer()
          ..closeDrawer();
        onTap();
      },
      selected: selected ?? false,
      leading: leading,
      subtitle: _subTitleStyle(subtitle, theme.textTheme.bodyMedium?.color),
    );

    final Widget tile;
    if (pageId == PageIDs.customContent) {
      tile = _FramedMasterTile(tile: masterTile);
    } else {
      tile = Padding(
        padding: const EdgeInsets.only(
          bottom: A.smallestSpacing,
          left: A.mediumSpacing,
          right: A.mediumSpacing,
        ),
        child: masterTile,
      );
    }

    return _PlayAbleMasterTile(
      audioPageType: audioPageType,
      selected: selected,
      pageId: pageId,
      tile: tile,
    );
  }
}

Widget? _titleStyle(Widget? child, Color? color) {
  if (child == null) {
    return child;
  }

  return DefaultTextStyle.merge(
    child: child,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(color: color),
  );
}

Widget? _subTitleStyle(Widget? child, Color? color) {
  if (child == null) {
    return child;
  }

  return DefaultTextStyle.merge(
    child: child,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(color: color),
  );
}

class _FramedMasterTile extends StatelessWidget {
  const _FramedMasterTile({required this.tile});

  final Widget tile;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SpacedDivider(top: 10, bottom: 10, right: 0, left: 0),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: A.mediumSpacing),
          child: tile,
        ),
        const SpacedDivider(top: 10, bottom: 10, right: 0, left: 0),
      ],
    );
  }
}

class _PlayAbleMasterTile extends ConsumerStatefulWidget {
  const _PlayAbleMasterTile({
    required this.pageId,
    required this.tile,
    required this.audioPageType,
    this.selected,
  });

  final String pageId;
  final AudioPageType audioPageType;
  final Widget tile;
  final bool? selected;

  @override
  ConsumerState<_PlayAbleMasterTile> createState() =>
      __PlayAbleMasterTileState();
}

class __PlayAbleMasterTileState extends ConsumerState<_PlayAbleMasterTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    if (PageIDs.permanent
        .whereNot((e) => e == PageIDs.likedAudios)
        .contains(widget.pageId)) {
      return widget.tile;
    }

    final isEnQueued = ref.watch(
      queueManagerProvider.select((q) => q.name == widget.pageId),
    );
    final isPlaying = ref.watch(playPauseManagerProvider);

    final playAnywhereAsync = ref.watch(playAnywhereManagerProvider);
    final isRunning = playAnywhereAsync.isLoading;
    final paramPageId = ref
        .read(playAnywhereManagerProvider.notifier)
        .activeParam
        ?.pageId;
    final busy = isRunning && paramPageId == widget.pageId;

    return MouseRegion(
      onEnter: (e) => setState(() => _hovered = true),
      onExit: (e) => setState(() => _hovered = false),
      child: Stack(
        children: [
          widget.tile,
          if (isEnQueued || _hovered || widget.selected == true)
            Positioned(
              right: 25,
              top: 12,
              child: SizedBox.square(
                dimension: A.tinyButtonSize,
                child: IconButton(
                  style: IconButton.styleFrom(
                    shape: const CircleBorder(),
                    backgroundColor: context.colorScheme.outline.scale(
                      lightness: context.colorScheme.isLight ? 0.4 : -0.1,
                    ),
                    foregroundColor: context.colorScheme.primary,
                    hoverColor: context.colorScheme.primary.withAlpha(80),
                    focusColor: context.colorScheme.primary.withAlpha(80),
                  ),
                  onPressed: isRunning
                      ? null
                      : () => ref
                            .read(playAnywhereManagerProvider.notifier)
                            .play(
                              PlayAnywhereParam(
                                pageId: widget.pageId,
                                audioPageType: widget.audioPageType,
                              ),
                            ),
                  icon: busy
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: Progress(strokeWidth: 1),
                        )
                      : Icon(
                          isPlaying && isEnQueued
                              ? context.icons.pause
                              : context.icons.playFilled,
                          size: A.tinyButtonIconSize,
                          color: context.theme.colorScheme.onSurface,
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
