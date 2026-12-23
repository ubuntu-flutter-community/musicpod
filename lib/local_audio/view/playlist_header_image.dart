import 'package:flutter/material.dart';

import '../../common/view/fall_back_header_image.dart';
import '../../extensions/build_context_x.dart';

import '../../common/theme/app_colors.dart';

class PlaylistHeaderImage extends StatelessWidget {
  const PlaylistHeaderImage({super.key, required this.pageId});

  final String pageId;

  @override
  Widget build(BuildContext context) => FallBackHeaderImage(
    color: AppColors.alphabetColor(pageId),
    child: Icon(context.icons.playlist, size: 65),
  );
}
