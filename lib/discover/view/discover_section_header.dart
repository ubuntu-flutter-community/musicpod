import 'package:flutter/material.dart';

import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';

class DiscoverSectionHeader extends StatelessWidget {
  const DiscoverSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onTap,
  });

  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    splashColor: Colors.transparent,
    borderRadius: BorderRadius.circular(A.containerRadius),
    child: Padding(
      padding: const EdgeInsets.only(bottom: A.compactSpacing),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null)
            trailing!
          else if (onTap != null)
            Icon(context.icons.chevron),
        ],
      ),
    ),
  );
}
