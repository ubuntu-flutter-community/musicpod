import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/icons.dart';
import '../../discover/view/podcast_genre_charts_page.dart';
import '../../discover/view/radio_discover_stations_page.dart';
import '../../extensions/build_context_x.dart';
import '../../podcasts/data/podcast_genre.dart';
import 'search_anchor_local_suggestions.dart';
import 'search_anchor_podcast_suggestions.dart';
import 'search_anchor_radio_suggestions.dart';
import 'search_anchor_section_header.dart';
import 'search_results_page.dart';

class SearchAnchorUnifiedSuggestions extends ConsumerWidget {
  const SearchAnchorUnifiedSuggestions({
    super.key,
    required this.query,
    required this.onDismiss,
  });

  final String query;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final trimmed = query.trim();

    if (trimmed.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SearchAnchorSectionHeader(title: l10n.discover),
          ListTile(
            dense: true,
            leading: Icon(Iconz.podcast),
            title: Text(l10n.charts),
            subtitle: Text(l10n.podcasts),
            onTap: () {
              onDismiss();
              ref
                  .read(routingManagerProvider.notifier)
                  .push(
                    pageId: PageIDs.podcastCharts(PodcastGenre.all.id),
                    builder: (_) =>
                        const PodcastGenreChartsPage(genre: PodcastGenre.all),
                  );
            },
          ),
          ListTile(
            dense: true,
            leading: Icon(Iconz.radio),
            title: Text(l10n.discover),
            subtitle: Text(l10n.radio),
            onTap: () {
              onDismiss();
              ref
                  .read(routingManagerProvider.notifier)
                  .push(
                    pageId: PageIDs.radioDiscover,
                    builder: (_) => const RadioDiscoverStationsPage(),
                  );
            },
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SearchAnchorSectionHeader(title: l10n.localAudio),
        SearchAnchorLocalSuggestions(query: trimmed, onDismiss: onDismiss),
        if (trimmed.length >= 2) ...[
          const Divider(height: 1),
          SearchAnchorSectionHeader(title: l10n.podcasts),
          SearchAnchorPodcastSuggestions(query: trimmed, onDismiss: onDismiss),
          const Divider(height: 1),
          SearchAnchorSectionHeader(title: l10n.radio),
          SearchAnchorRadioSuggestions(query: trimmed, onDismiss: onDismiss),
        ],
        const Divider(height: 1),
        ListTile(
          contentPadding: const EdgeInsets.all(A.mediumPlusSpacing),
          dense: true,
          leading: Icon(Iconz.search),
          title: Text('${l10n.all}: "$trimmed"'),
          onTap: () {
            onDismiss();
            ref
                .read(routingManagerProvider.notifier)
                .push(
                  pageId: PageIDs.search(trimmed),
                  builder: (_) => SearchResultsPage(query: trimmed),
                );
          },
        ),
      ],
    );
  }
}
