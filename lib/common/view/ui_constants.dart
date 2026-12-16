import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

const kLargestSpace = A.largeSpacing;

const kMediumSpace = A.mediumSpacing;

const kMediumPlusSpace = A.mediumPlusSpacing;

const kSmallestSpace = A.smallestSpacing;

const kTinyButtonSize = A.tinyButtonSize;

const kTinyButtonIconSize = A.tinyButtonIconSize;

const kDesktopSearchBarWidth = A.desktopSearchBarWidth;

const kMobileSearchBarWidth = A.mobileSearchBarWidth;

const kFullWindowPlayerImageSize = A.fullWindowPlayerImageSize;

const kPlayerExplorerWidth = A.playerExplorerWidth;

const kMaxAudioPageHeaderHeight = A.maxAudioPageHeaderHeight;

const kSnackBarDuration = Duration(seconds: 10);

const kAudioTilePadding = EdgeInsets.zero;

const kAudioTrackWidth = 40.0;

const kGridPadding = EdgeInsets.only(
  top: 0,
  bottom: kLargestSpace,
  left: kLargestSpace,
  right: kLargestSpace,
);

const kAudioCardDimension = 150.0;

const kMobileAudioCardDimension = 135.0;

const kAudioCardBottomHeight = 50.0;

const kMasterDetailBreakPoint = 720.0;

const kMasterDetailSideBarWidth = 250.0;

const kAdaptivContainerBreakPoint = 1200.0;

const kAudioCardGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: kAudioCardDimension + 40,
  mainAxisExtent: kAudioCardDimension + kAudioCardBottomHeight + 8,
  mainAxisSpacing: 0,
  crossAxisSpacing: 10,
);

const kAudioCardMobileGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: kMobileAudioCardDimension + 40,
  mainAxisExtent: kMobileAudioCardDimension + kAudioCardBottomHeight + 8,
  mainAxisSpacing: 0,
  crossAxisSpacing: 10,
);

const kDiskGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: kAudioCardDimension + 10,
  mainAxisSpacing: 10,
  crossAxisSpacing: 10,
);

const kAudioControlPanelPadding = EdgeInsets.only(
  top: kLargestSpace / 2,
  left: kLargestSpace,
  right: kLargestSpace,
  bottom: kLargestSpace / 2,
);

const kMainPageIconPadding = EdgeInsets.only(right: 4.0);

const kAudioHeaderDescriptionWidth = 400.0;

const kShowLeadingThreshold = 500;

const kMusicPodDefaultColor = AppColors.defaultAccent;

const kMobileScaffoldBackgroundColor = AppColors.mobileScaffoldBackground;

const kDialogWidthMedium = A.dialogWidthMedium;
const kDialogWidthSmall = A.dialogWidthSmall;
const kDialogWidthLarge = A.dialogWidthLarge;
