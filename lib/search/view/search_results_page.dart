import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/theme/app_layout.dart';
import '../../common/view/header_bar.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../radio/view/radio_connect_mixin.dart';
import 'sliver_search_results_local.dart';
import 'sliver_search_results_podcasts.dart';
import 'sliver_search_results_radio.dart';

class SearchResultsPage extends ConsumerWidget with RadioConnectMixin {
  const SearchResultsPage({super.key, required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    registerRadioConnectHandler(context, ref);

    final trimmed = query.trim();

    final titleWidget = Text(
      '${context.l10n.search}: $trimmed',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    return Scaffold(
      appBar: isMobile ? null : HeaderBar(title: titleWidget),
      body: CustomScrollView(
        slivers: [
          if (isMobile) SliverHeaderBar(title: titleWidget),
          SliverSearchResultsLocal(
            query: trimmed,
            showTrailingDivider: trimmed.length >= 2,
          ),
          if (trimmed.length >= 2) ...[
            SliverPadding(
              padding: AppLayout.gridPadding.copyWith(
                top: 0,
                bottom: A.bigSpacing,
              ),
              sliver: SliverSearchResultsPodcasts(query: trimmed),
            ),
            SliverPadding(
              padding: AppLayout.gridPadding.copyWith(
                top: 0,
                bottom: A.bigSpacing,
              ),
              sliver: const SliverToBoxAdapter(
                child: Divider(height: 0.1, thickness: 0.0),
              ),
            ),
            SliverPadding(
              padding: AppLayout.gridPadding.copyWith(top: 0),
              sliver: SliverSearchResultsRadio(query: trimmed),
            ),
          ],
        ],
      ),
    );
  }
}
