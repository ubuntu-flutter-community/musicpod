import 'package:flutter/material.dart';

import '../../extensions/platform_x.dart';
import 'app_dimens.dart';

abstract final class AppLayout {
  static const EdgeInsets gridPadding = EdgeInsets.only(
    top: 0,
    bottom: A.largeSpacing,
    left: A.largeSpacing,
    right: A.largeSpacing,
  );

  static const SliverGridDelegateWithMaxCrossAxisExtent
  desktopAudioCardGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: A.audioCardDimension + 40,
    mainAxisExtent:
        A.audioCardDimension + A.audioCardBottomHeight + A.smallSpacing,
    mainAxisSpacing: 0,
    crossAxisSpacing: A.mediumSpacing,
  );

  static const SliverGridDelegateWithMaxCrossAxisExtent
  mobileAudioCardGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: A.mobileAudioCardDimension + 40,
    mainAxisExtent:
        A.mobileAudioCardDimension + A.audioCardBottomHeight + A.smallSpacing,
    mainAxisSpacing: 0,
    crossAxisSpacing: A.mediumSpacing,
  );

  static SliverGridDelegate get audioCardGridDelegate =>
      isMobile ? mobileAudioCardGridDelegate : desktopAudioCardGridDelegate;

  static const SliverGridDelegateWithMaxCrossAxisExtent diskGridDelegate =
      SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: A.audioCardDimension + A.mediumSpacing,
        mainAxisSpacing: A.mediumSpacing,
        crossAxisSpacing: A.mediumSpacing,
      );

  static double get audioCardDimension =>
      isMobile ? A.mobileAudioCardDimension : A.audioCardDimension;

  static double get inputHeight => isMobile ? 40.0 : 36.0;
}
