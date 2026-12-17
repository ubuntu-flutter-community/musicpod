import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/data/play_anywhere_param.dart';
import '../../app/play_anywhere_manager.dart';
import '../../app/routing_manager.dart';
import '../../common/data/audio.dart';
import '../../common/theme/app_dimens.dart';
import '../../common/view/audio_fall_back_icon.dart';
import '../../common/view/audio_page_type.dart';
import '../../common/view/safe_network_image.dart';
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
    final colorScheme = context.colorScheme;
    final l10n = context.l10n;
    final url = station.imageUrl ?? station.albumArtUrl ?? '';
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
    final fallback = ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: AudioFallBackIcon(audio: station, iconSize: A.extraBigSpacing),
      ),
    );

    return Material(
      type: selected ? MaterialType.canvas : MaterialType.transparency,
      color: selected
          ? colorScheme.primaryContainer.withValues(alpha: 0.35)
          : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(A.buttonRadius),
        side: BorderSide(
          color: selected ? colorScheme.primary : theme.dividerColor,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: A.radioSearchCardHeight,
              height: A.radioSearchCardHeight,
              child: url.isEmpty
                  ? fallback
                  : SafeNetworkImage(
                      url: url,
                      width: A.radioSearchCardHeight,
                      height: A.radioSearchCardHeight,
                      fit: BoxFit.cover,
                      loadingWidget: fallback,
                      errorWidget: fallback,
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: A.defaultSpacing,
                  vertical: A.smallSpacing,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TapAbleText(
                      text: station.title ?? l10n.unknown,
                      maxLines: 1,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: selected ? theme.contrastyPrimary : null,
                      ),
                      onTap: station.uuid == null
                          ? null
                          : () => ref
                                .read(routingManagerProvider.notifier)
                                .push(
                                  pageId: station.uuid!,
                                  builder: (_) =>
                                      StationPage(uuid: station.uuid!),
                                ),
                    ),
                    const SizedBox(height: A.tinySpacing),
                    Text(
                      tagsText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (metaParts.isNotEmpty)
                      Text(
                        metaParts.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: A.smallSpacing),
              child: Center(
                child: StaredStationIconButton(
                  audio: station,
                  color: selected && playing ? theme.contrastyPrimary : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
