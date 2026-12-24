import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/header_bar.dart';
import '../../common/theme/app_layout.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../radio/view/radio_connect_mixin.dart';
import 'sliver_search_results_local.dart';
import 'sliver_search_results_podcasts_full.dart';
import 'sliver_search_results_radio_full.dart';

enum SearchResultsSection { local, podcasts, radio }

class SearchSectionResultsPage extends ConsumerWidget with RadioConnectMixin {
  const SearchSectionResultsPage({
    super.key,
    required this.query,
    required this.section,
  });

  final String query;
  final SearchResultsSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (section == SearchResultsSection.radio) {
      registerRadioConnectHandler(context, ref);
    }

    final l10n = context.l10n;
    final trimmed = query.trim();
    final sectionTitle = switch (section) {
      SearchResultsSection.local => l10n.localAudio,
      SearchResultsSection.podcasts => l10n.podcasts,
      SearchResultsSection.radio => l10n.radio,
    };

    final titleWidget = Text(
      '$sectionTitle · $trimmed',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    return Scaffold(
      appBar: isMobile ? null : HeaderBar(title: titleWidget),
      body: CustomScrollView(
        slivers: [
          if (isMobile) SliverHeaderBar(title: titleWidget),
          switch (section) {
            SearchResultsSection.local => SliverSearchResultsLocal(
              query: trimmed,
              isPreview: false,
            ),
            SearchResultsSection.podcasts => SliverPadding(
              padding: AppLayout.gridPadding.copyWith(top: 0),
              sliver: SliverSearchResultsPodcastsFull(query: trimmed),
            ),
            SearchResultsSection.radio => SliverPadding(
              padding: AppLayout.gridPadding.copyWith(top: 0),
              sliver: SliverSearchResultsRadioFull(query: trimmed),
            ),
          },
        ],
      ),
    );
  }
}
