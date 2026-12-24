import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/view/adaptive_multi_layout_body.dart';
import '../../common/view/audio_fall_back_icon.dart';
import '../../common/view/audio_page_header.dart';
import '../../common/view/audio_page_type.dart';
import '../../common/view/avatar_play_button.dart';
import '../../common/view/header_bar.dart';
import '../../common/view/no_search_result_page.dart';
import '../../common/view/progress.dart';
import '../../common/view/safe_network_image.dart';
import '../../common/view/stared_station_icon_button.dart';
import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../manager/station_manager.dart';
import 'radio_history_list.dart';
import 'radio_page_copy_histoy_button.dart';
import 'radio_page_tag_bar.dart';
import 'station_error_page.dart';

import '../../common/theme/app_colors.dart';

class StationPage extends ConsumerWidget {
  const StationPage({super.key, required this.uuid});

  final String uuid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stationAsync = ref.watch(stationManagerProvider(uuid));
    final hasStation = stationAsync.hasValue && stationAsync.value != null;

    return Scaffold(
      appBar: isMobile && hasStation ? null : const HeaderBar(),
      body: _StationPageBody(uuid: uuid),
    );
  }
}

class _StationPageBody extends ConsumerWidget {
  const _StationPageBody({required this.uuid});

  final String uuid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stationAsync = ref.watch(stationManagerProvider(uuid));

    return stationAsync.when(
      loading: () => const Center(child: Progress()),
      error: (error, _) => StationErrorPage(uuid: uuid, error: error),
      data: (station) {
        if (station == null) {
          return NoSearchResultPage(
            message: Text(context.l10n.stationNotFound),
          );
        }
        return AdaptiveMultiLayoutBody(
          header: AudioPageHeader(
            title: station.title ?? station.uuid ?? '',
            subTitle: station.codec == null ? null : station.codec ?? '',
            label: '${context.l10n.station} · ${station.bitRate ?? ''} kbps',
            description: SizedBox(
              width: A.audioHeaderDescriptionWidth,
              child: RadioPageTagBar(station: station),
            ),
            image: station.imageUrl == null
                ? AudioFallBackIcon(
                    iconSize: A.maxAudioPageHeaderHeight / 2,
                    audio: station,
                    color: AppColors.alphabetColor(station.uuid ?? 'a'),
                  )
                : SafeNetworkImage(
                    loadingWidget: AudioFallBackIcon(
                      iconSize: A.maxAudioPageHeaderHeight / 2,
                      audio: station,
                      color: AppColors.alphabetColor(station.uuid ?? 'a'),
                    ),
                    errorWidget: AudioFallBackIcon(
                      iconSize: A.maxAudioPageHeaderHeight / 2,
                      audio: station,
                      color: AppColors.alphabetColor(station.uuid ?? 'a'),
                    ),
                    url: station.imageUrl!,
                    fit: BoxFit.scaleDown,
                  ),
          ),
          sliverBody: (constraints) => SliverRadioHistoryList(
            filter: station.title,
            allowNavigation: false,
          ),
          controlPanel: _StationPageControlPanel(uuid: uuid),
        );
      },
    );
  }
}

class _StationPageControlPanel extends ConsumerWidget {
  const _StationPageControlPanel({required this.uuid});

  final String uuid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final station = ref.watch(stationManagerProvider(uuid)).value;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      spacing: A.smallestSpacing,
      children: [
        StaredStationIconButton(audio: station),
        if (station?.uuid != null) ...[
          AvatarPlayButton(
            pageId: station!.uuid!,
            audioPageType: AudioPageType.radio,
          ),
          RadioPageCopyHistoryButton(station: station),
        ],
      ],
    );
  }
}
