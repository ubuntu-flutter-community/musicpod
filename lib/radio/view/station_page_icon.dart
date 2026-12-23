import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/safe_network_image.dart';
import '../../common/view/side_bar_fall_back_image.dart';
import '../../extensions/build_context_x.dart';
import '../manager/station_manager.dart';

import '../../common/theme/app_dimens.dart';
import '../../common/theme/app_colors.dart';

class StationPageIcon extends ConsumerWidget {
  const StationPageIcon({
    super.key,
    required this.uuid,
    required this.selected,
    this.dimension,
  });

  final String uuid;
  final bool selected;
  final double? dimension;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imageResult = ref.watch(stationImageManagerProvider(uuid));

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        color: context.theme.cardColor,
        height: dimension ?? A.sideBarImageSize,
        width: dimension ?? A.sideBarImageSize,
        child: imageResult.when(
          loading: () => _getIcon(context, selected),
          error: (error, _) => _getIcon(context, selected),
          data: (url) => url == null
              ? _getIcon(context, selected)
              : SafeNetworkImage(
                  errorWidget: _getIcon(context, selected),
                  height: dimension ?? A.sideBarImageSize,
                  width: dimension ?? A.sideBarImageSize,
                  loadingWidget: Center(child: _getIcon(context, selected)),
                  cacheHeight: ((dimension ?? A.sideBarImageSize) * 2).toInt(),
                  cacheWidth: ((dimension ?? A.sideBarImageSize) * 2).toInt(),
                  fit: BoxFit.fitHeight,
                  url: url,
                  filterQuality: FilterQuality.medium,
                ),
        ),
      ),
    );
  }

  SideBarFallBackImage _getIcon(BuildContext context, bool selected) =>
      SideBarFallBackImage(
        height: dimension ?? A.sideBarImageSize,
        width: dimension ?? A.sideBarImageSize,
        color: AppColors.alphabetColor(uuid),
        child: Icon(
          selected ? context.icons.starFilled : context.icons.star,
          size: dimension != null ? dimension! * 0.5 : null,
        ),
      );
}
