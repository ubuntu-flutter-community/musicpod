import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/nav_back_button.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../manager/search_trigger_manager.dart';
import 'search_anchor_unified_suggestions.dart';
import 'search_results_page.dart';

import '../../common/theme/app_layout.dart';

class MusicPodSearchBar extends ConsumerStatefulWidget {
  const MusicPodSearchBar({
    super.key,
    this.showBackButton = false,
    this.compact = false,
  });

  const MusicPodSearchBar.icon({super.key})
    : showBackButton = false,
      compact = true;

  final bool showBackButton;
  final bool compact;

  @override
  ConsumerState<MusicPodSearchBar> createState() => _MusicPodSearchBarState();
}

class _MusicPodSearchBarState extends ConsumerState<MusicPodSearchBar> {
  // Owned and disposed safely by SearchAnchor (and its closing _SearchViewRoute)
  // so navigating away while the search view closes never disposes it early.
  SearchController? _attachedController;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(onKeyEvent: _handleKeyEvent);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final controller = _attachedController;
    if (controller == null || !controller.isAttached || controller.isOpen) {
      return KeyEventResult.ignored;
    }

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      controller.clear();
      controller.openView();
      return KeyEventResult.handled;
    }

    final keyboard = HardwareKeyboard.instance;
    final hasModifier =
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed;
    final char = event.character;
    if (!hasModifier && char != null && char.trim().isNotEmpty) {
      controller.text = char;
      controller.selection = TextSelection.collapsed(offset: char.length);
      controller.openView();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  void _closeViewIfOpen(SearchController controller) {
    if (controller.isAttached && controller.isOpen) {
      controller.closeView('');
    }
  }

  void _submitQuery(String rawQuery) {
    final trimmed = rawQuery.trim();
    if (trimmed.isEmpty) return;
    final controller = _attachedController;
    if (controller != null) {
      _closeViewIfOpen(controller);
    }
    ref
        .read(routingManagerProvider.notifier)
        .push(
          pageId: PageIDs.search(trimmed),
          builder: (_) => SearchResultsPage(query: trimmed),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final hintText = context.l10n.search;
    final barRadius = context.isYaruTheme ? A.buttonRadius : 100.0;
    final barHeight = isMobile ? AppLayout.inputHeight : A.titleBarSearchHeight;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(barRadius),
      borderSide: BorderSide(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
        width: 0.8,
      ),
    );
    final fillColor = theme.colorScheme.onSurface.withValues(alpha: 0.03);

    ref.listen(searchTriggerManagerProvider, (previous, next) {
      if (previous?.nonce == next.nonce) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;
      final controller = _attachedController;
      if (controller == null || !controller.isAttached) return;
      final initialQuery = next.initialQuery ?? '';
      controller.text = initialQuery;
      if (!controller.isOpen) {
        controller.openView();
      }
    });

    final searchAnchor = SearchAnchor(
      isFullScreen: isMobile || context.isPortrait,
      viewHintText: hintText,
      viewBackgroundColor: theme.dialogTheme.backgroundColor,
      viewSurfaceTintColor: Colors.transparent,
      dividerColor: theme.dividerColor,
      viewShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(A.containerRadius),
        side: BorderSide(color: theme.dividerColor),
      ),
      viewConstraints: const BoxConstraints(
        minWidth: A.mobileSearchBarWidth,
        maxWidth: A.desktopSearchBarWidth,
        minHeight: 240,
        maxHeight: 560,
      ),
      viewOnSubmitted: _submitQuery,
      builder: (context, controller) {
        _attachedController = controller;
        if (widget.compact) {
          return IconButton(
            tooltip: hintText,
            icon: Icon(context.icons.search),
            onPressed: () {
              controller.clear();
              controller.openView();
            },
          );
        }
        return TextField(
          controller: controller,
          focusNode: _focusNode,
          readOnly: true,
          style: theme.textTheme.bodyMedium,
          textAlignVertical: TextAlignVertical.center,
          onTap: () {
            controller.clear();
            controller.openView();
          },
          decoration: InputDecoration(
            hintText: hintText,
            fillColor: fillColor,
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: BorderSide(
                color: theme.colorScheme.primary,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: A.compactSpacing,
            ),
            prefixIcon: widget.showBackButton
                ? SizedBox.square(
                    dimension: barHeight,
                    child: const NavBackButton(),
                  )
                : Icon(context.icons.search, size: A.iconSize),
          ),
        );
      },
      suggestionsBuilder: (context, controller) => [
        SearchAnchorUnifiedSuggestions(
          query: controller.text,
          onDismiss: () => _closeViewIfOpen(controller),
        ),
      ],
    );

    if (widget.compact) {
      return searchAnchor;
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: A.desktopSearchBarWidth),
      child: ClipRRect(
        child: SizedBox(
          width: double.infinity,
          height: barHeight,
          child: searchAnchor,
        ),
      ),
    );
  }
}
