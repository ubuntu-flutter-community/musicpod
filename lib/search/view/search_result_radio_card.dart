import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/data/play_anywhere_param.dart';
import '../../app/play_anywhere_manager.dart';
import '../../app/routing_manager.dart';
import '../../common/data/audio.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_page_type.dart';
import '../../common/view/audio_tile_image.dart';
import '../../common/view/media_tile_card.dart';
import '../../common/view/stared_station_icon_button.dart';
import '../../common/view/tapable_text.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/theme_data_x.dart';
import '../../radio/view/station_page.dart';

class SearchResultRadioCard extends ConsumerWidget {
  const SearchResultRadioCard({
    super.key,
    required this.station,
    required this.selected,
    required this.playing,
  });

  final Audio station;
  final bool selected;
  final bool playing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final l10n = context.l10n;
    final tagsText = station.tags?.isNotEmpty == true
        ? station.tags!.take(3).join(' · ')
        : l10n.station;
    final codec = station.codec?.trim();
    final metaParts = <String>[
      if ((station.bitRate ?? 0) > 0) '${station.bitRate} kbps',
      if (codec != null && codec.isNotEmpty && codec.toUpperCase() != 'UNKNOWN')
        codec,
      if ((station.clicks ?? 0) > 0) '${station.clicks} ${l10n.clicks}',
      if (station.language?.trim().isNotEmpty == true)
        station.language!.split(',').first.trim(),
    ];

    return MediaTileCard(
      selected: selected,
      onTap: () {
        if (station.uuid == null) return;
        ref
            .read(playAnywhereManagerProvider.notifier)
            .play(
              PlayAnywhereParam(
                pageId: station.uuid!,
                audioPageType: AudioPageType.radio,
              ),
            );
      },
      leading: AudioTileImage(size: A.audioTrackWidth, audio: station),
      title: TapAbleText(
        text: station.title ?? l10n.unknown,
        maxLines: 1,
        style: context.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
          color: selected ? theme.contrastyPrimary : null,
        ),
        onTap: station.uuid == null
            ? null
            : () => ref
                  .read(routingManagerProvider.notifier)
                  .push(
                    pageId: station.uuid!,
                    builder: (_) => StationPage(uuid: station.uuid!),
                  ),
      ),
      subtitle: Text(tagsText),
      extraSubtitle: metaParts.isNotEmpty ? Text(metaParts.join(' · ')) : null,
      trailing: StaredStationIconButton(
        audio: station,
        color: selected && playing ? theme.contrastyPrimary : null,
      ),
    );
  }
}
