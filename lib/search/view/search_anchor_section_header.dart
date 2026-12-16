import 'package:flutter/material.dart';

import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';

class SearchAnchorSectionHeader extends StatelessWidget {
  const SearchAnchorSectionHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        A.defaultSpacing,
        A.compactSpacing,
        A.defaultSpacing,
        A.tinySpacing,
      ),
      child: Text(
        title,
        style: context.textTheme.labelMedium?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
