import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/icons.dart';
import '../../common/view/theme.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../manager/search_trigger_manager.dart';
import 'search_anchor_unified_suggestions.dart';
import 'search_results_page.dart';

class MusicPodSearchBar extends ConsumerStatefulWidget {
  const MusicPodSearchBar({super.key});

  @override
  ConsumerState<MusicPodSearchBar> createState() => _MusicPodSearchBarState();
}

class _MusicPodSearchBarState extends ConsumerState<MusicPodSearchBar> {
  // Owned and disposed safely by SearchAnchor (and its closing _SearchViewRoute)
  // so navigating away while the search view closes never disposes it early.
  SearchController? _attachedController;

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
          pageId: 'search:${trimmed.toLowerCase()}',
          builder: (_) => SearchResultsPage(query: trimmed),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final useYaruTheme = context.isYaruTheme;
    final hintText = context.l10n.search;
    final barRadius = getSearchBarBorderRadius(useYaruTheme);
    final barHeight = isMobile ? getInputHeight() : A.titleBarSearchHeight;
    final borderless = OutlineInputBorder(
      borderRadius: BorderRadius.circular(barRadius),
      borderSide: BorderSide.none,
    );
    final fillColor = theme.colorScheme.surfaceContainerHigh;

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

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: A.desktopSearchBarWidth),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(barRadius),
        child: SizedBox(
          width: double.infinity,
          height: barHeight,
          child: SearchAnchor(
            isFullScreen: context.isPortrait,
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
              return TextField(
                controller: controller,
                readOnly: true,
                style: useYaruTheme ? theme.textTheme.bodyMedium : null,
                textAlignVertical: TextAlignVertical.center,
                onTap: () {
                  controller.clear();
                  controller.openView();
                },
                decoration: useYaruTheme
                    ? createYaruDecoration(
                        theme: theme,
                        hintText: hintText,
                        fillColor: fillColor,
                        border: borderless,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: A.compactSpacing,
                        ),
                        prefixIcon: Icon(Iconz.search, size: A.iconSize),
                      )
                    : createMaterialDecoration(
                        colorScheme: theme.colorScheme,
                        hintText: hintText,
                        fillColor: fillColor,
                        border: borderless,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: A.compactSpacing,
                        ),
                        prefixIcon: Icon(Iconz.search, size: A.iconSize),
                      ),
              );
            },
            suggestionsBuilder: (context, controller) => [
              SearchAnchorUnifiedSuggestions(
                query: controller.text,
                onDismiss: () => _closeViewIfOpen(controller),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
