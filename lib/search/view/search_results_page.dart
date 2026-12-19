import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/view/header_bar.dart';
import '../../common/view/theme.dart';
import '../../common/view/ui_constants.dart';
import '../../extensions/build_context_x.dart';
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

    return Scaffold(
      appBar: const HeaderBar(showSearchBarOnMobile: true),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: kGridPadding.copyWith(
              top: A.smallSpacing,
              bottom: A.defaultSpacing,
            ),
            sliver: SliverToBoxAdapter(
              child: Text(
                '${context.l10n.search}: $trimmed',
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w300,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          SliverPadding(
            padding: kGridPadding.copyWith(top: 0, bottom: A.bigSpacing),
            sliver: const SliverToBoxAdapter(
              child: Divider(height: 0.1, thickness: 0.0),
            ),
          ),
          SliverSearchResultsLocal(
            query: trimmed,
            showTrailingDivider: trimmed.length >= 2,
          ),
          if (trimmed.length >= 2) ...[
            SliverPadding(
              padding: kGridPadding.copyWith(top: 0, bottom: A.bigSpacing),
              sliver: SliverSearchResultsPodcasts(query: trimmed),
            ),
            SliverPadding(
              padding: kGridPadding.copyWith(top: 0, bottom: A.bigSpacing),
              sliver: const SliverToBoxAdapter(
                child: Divider(height: 0.1, thickness: 0.0),
              ),
            ),
            SliverPadding(
              padding: kGridPadding.copyWith(
                top: 0,
                bottom: bottomPlayerPageGap,
              ),
              sliver: SliverSearchResultsRadio(query: trimmed),
            ),
          ],
        ],
      ),
    );
  }
}
