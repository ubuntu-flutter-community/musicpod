import 'package:flutter/material.dart';

import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';

class SearchResultsSubHeader extends StatelessWidget {
  const SearchResultsSubHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: A.smallSpacing),
      child: Text(
        title,
        style: context.textTheme.titleSmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
