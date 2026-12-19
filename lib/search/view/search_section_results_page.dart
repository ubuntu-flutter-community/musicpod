import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/header_bar.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../discover/view/discover_section_header.dart';
import '../../extensions/build_context_x.dart';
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

    return Scaffold(
      appBar: const HeaderBar(showSearchBarOnMobile: true),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: kGridPadding.copyWith(top: A.smallSpacing, bottom: 0),
            sliver: SliverToBoxAdapter(
              child: DiscoverSectionHeader(title: '$sectionTitle · $trimmed'),
            ),
          ),
          switch (section) {
            SearchResultsSection.local => SliverSearchResultsLocal(
              query: trimmed,
              isPreview: false,
            ),
            SearchResultsSection.podcasts => SliverPadding(
              padding: kGridPadding.copyWith(
                top: 0,
                bottom: bottomPlayerPageGap,
              ),
              sliver: SliverSearchResultsPodcastsFull(query: trimmed),
            ),
            SearchResultsSection.radio => SliverPadding(
              padding: kGridPadding.copyWith(
                top: 0,
                bottom: bottomPlayerPageGap,
              ),
              sliver: SliverSearchResultsRadioFull(query: trimmed),
            ),
          },
        ],
      ),
    );
  }
}
