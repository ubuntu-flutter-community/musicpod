import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lrc/lrc.dart';
import 'package:scroll_to_index/scroll_to_index.dart';

import '../../common/data/audio.dart';
import '../../common/data/audio_type.dart';
import '../../common/data/retry_capsule.dart';
import '../../common/view/error_retry_body.dart';
import '../../common/view/progress.dart';
import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/string_x.dart';
import '../../extensions/theme_data_x.dart';
import '../../player/manager/current_audio_manager.dart';
import '../../player/manager/icy_metadata_manager.dart';
import '../../player/manager/position_manager.dart';
import '../../settings/data/shared_preferences_keys.dart';
import '../../settings/manager/settings_manager.dart';
import '../data/lyrics_and_art_result_and_param.dart';
import '../lyrics_manager.dart';

class LyricsViewer extends ConsumerWidget {
  const LyricsViewer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audio = ref.watch(currentAudioManagerProvider);
    final splitByDash = ref
        .watch(icyMetadataManagerProvider)
        ?.icyTitle
        .splitByDash;
    final title = audio?.audioType != AudioType.radio
        ? null
        : splitByDash?.songName;
    final artist = audio?.audioType != AudioType.radio
        ? null
        : splitByDash?.artist;

    final tryToFetchOnline =
        ref.watch(settingsBoolManagerProvider(SPKeys.tryToFetchLyricsOnline)) ??
        true;
    final lyricsAutoScroll =
        ref.watch(settingsBoolManagerProvider(SPKeys.lyricsAutoScroll)) ?? true;

    return _PlayerLyrics(
      audio: audio,
      title: title,
      artist: artist,
      tryToFetchOnline: tryToFetchOnline,
      autoScroll: (audio?.isLocal ?? false) && lyricsAutoScroll,
      highlightCurrentLine: audio?.isLocal ?? false,
    );
  }
}

class _PlayerLyrics extends ConsumerWidget {
  const _PlayerLyrics({
    this.audio,
    this.title,
    this.artist,
    required this.tryToFetchOnline,
    required this.autoScroll,
    this.highlightCurrentLine = true,
  });

  final Audio? audio;
  final String? title;
  final String? artist;
  final bool tryToFetchOnline;
  final bool autoScroll;
  final bool highlightCurrentLine;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(lyricsManagerProvider(_param()))
      .when(
        loading: () => const Center(child: Progress()),
        error: (error, stackTrace) => Center(
          child: ErrorRetryBody(
            error: error,
            errorText: context.l10n.fetchingLyricsOnlineFailed,
            stackTrace: stackTrace,
            errorTextStyle: context.textTheme.bodyLarge,
            retryCapsule: RetryCapsule(
              retryViewId:
                  '${audio?.toString() ?? ''}_${title ?? ''}_${artist ?? ''}',
              onRetry: () => ref.invalidate(lyricsManagerProvider(_param())),
            ),
          ),
        ),
        data: (result) => result == null
            ? const _NoLyricsFound()
            : result.lrcLines != null && result.lrcLines!.isNotEmpty
            ? _LrcLineViewer(
                padding: _padding(),
                lrc: result.lrcLines!,
                autoScroll: autoScroll,
                highlightCurrentLine: highlightCurrentLine,
              )
            : result.plainLyrics != null && result.plainLyrics!.isNotEmpty
            ? SingleChildScrollView(
                padding: _padding(),
                child: SelectableText(
                  result.plainLyrics!.trim(),
                  style: _lyricsTextStyle(theme: context.theme),
                ),
              )
            : const _NoLyricsFound(),
      );

  LyricsAndArtParam _param() => LyricsAndArtParam(
    audio: audio,
    title: title,
    artist: artist,
    tryToFetchOnline: tryToFetchOnline,
  );

  EdgeInsets _padding() => const EdgeInsets.only(
    top: A.bigSpacing,
    bottom: A.bigSpacing,
    left: A.bigSpacing,
    right: A.bigSpacing,
  );
}

class _NoLyricsFound extends StatelessWidget {
  const _NoLyricsFound();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(A.largeSpacing),
    child: Text(context.l10n.noLyricsFound),
  );
}

class _LrcLineViewer extends ConsumerStatefulWidget {
  const _LrcLineViewer({
    required this.lrc,
    required this.autoScroll,
    this.highlightCurrentLine = true,
    required this.padding,
  });

  final bool autoScroll;
  final List<LrcLine> lrc;
  final bool highlightCurrentLine;
  final EdgeInsets padding;

  @override
  ConsumerState<_LrcLineViewer> createState() => _LrcLineViewerState();
}

class _LrcLineViewerState extends ConsumerState<_LrcLineViewer> {
  late AutoScrollController _controller;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _controller = AutoScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final position = ref.watch(positionManagerProvider);
    final maybe = widget.lrc.firstWhereOrNull(
      (e) => e.timestamp.inSeconds == position?.inSeconds,
    );
    if (maybe != null && widget.highlightCurrentLine) {
      _selectedIndex = widget.lrc.indexOf(maybe);
    }

    if (_selectedIndex != null && widget.autoScroll) {
      _controller.scrollToIndex(
        _selectedIndex!,
        preferPosition: AutoScrollPosition.middle,
      );
    }

    final color = context.theme.contrastyPrimary;
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(
        context,
      ).copyWith(scrollbars: !widget.autoScroll),
      child: ListView.builder(
        padding: widget.padding,
        controller: _controller,
        itemCount: widget.lrc.length,
        itemBuilder: (context, index) => AutoScrollTag(
          index: index,
          controller: _controller,
          key: ValueKey(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            child: ListTile(
              key: ValueKey('${index}_tile'),
              selected: _selectedIndex == index,
              selectedTileColor: Colors.transparent,
              selectedColor: color,
              title: Text(
                widget.lrc.elementAt(index).lyrics,
                style: _lyricsTextStyle(
                  theme: context.theme,
                  index: index,
                  selectedIndex: _selectedIndex,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle? _lyricsTextStyle({
  required ThemeData theme,
  int? index,
  int? selectedIndex,
}) {
  return theme.textTheme.bodyLarge?.copyWith(
    fontSize: selectedIndex != null && selectedIndex == index ? 18 : 15,
    fontWeight: index == null
        ? null
        : selectedIndex == index
        ? FontWeight.bold
        : FontWeight.w300,
    color: index == null
        ? theme.colorScheme.onSurface
        : selectedIndex == index
        ? theme.contrastyPrimary
        : null,
  );
}
