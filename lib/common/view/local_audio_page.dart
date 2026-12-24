import 'package:flutter/material.dart';

import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../data/audio.dart';
import 'adaptive_multi_layout_body.dart';
import 'audio_page_header.dart';
import 'audio_page_type.dart';
import 'avatar_play_button.dart';
import 'header_bar.dart';
import 'no_search_result_page.dart';
import 'progress.dart';
import 'sliver_local_audio_tile_list.dart';

class LocalAudioPage extends StatelessWidget {
  const LocalAudioPage({
    super.key,
    required this.pageId,
    this.audios,
    required this.audioPageType,
    this.onPageSubTitleTab,
    this.onPageLabelTab,
    this.pageTitle,
    this.pageSubTitle,
    this.pageLabel,
    this.image,
    this.controlPanel,
    this.noSearchResultMessage,
    this.noSearchResultIcons,
    this.description,
    required this.startNewPlaylistOnTap,
  });

  final String pageId;
  final List<Audio>? audios;
  final AudioPageType audioPageType;

  final String? pageTitle;
  final String? pageSubTitle;
  final String? pageLabel;
  final Widget? image;
  final Widget? description;

  final void Function(String text)? onPageSubTitleTab;
  final void Function(String)? onPageLabelTab;

  final Widget? controlPanel;

  final Widget? noSearchResultMessage;
  final Widget? noSearchResultIcons;
  final bool startNewPlaylistOnTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isMobile ? null : const HeaderBar(),
      body: AdaptiveMultiLayoutBody(
        header: AudioPageHeader(
          title: pageTitle ?? context.l10n.album,
          image: image,
          subTitle: pageSubTitle,
          label: pageLabel,
          onLabelTab: audioPageType == AudioPageType.likedAudio
              ? null
              : onPageLabelTab,
          onSubTitleTab: onPageSubTitleTab,
          description: description,
        ),
        controlPanel:
            controlPanel ??
            AvatarPlayButton(pageId: pageId, audioPageType: audioPageType),
        sliverBody: (constraints) => audios == null
            ? const SliverToBoxAdapter(child: Center(child: Progress()))
            : audios!.isEmpty
            ? SliverToBoxAdapter(
                child: NoSearchResultPage(
                  message: noSearchResultMessage,
                  icon: noSearchResultIcons,
                ),
              )
            : SliverLocalAudioTileList(
                audioPageType: audioPageType,
                audios: audios!,
                pageId: pageId,
                onSubTitleTab: onPageLabelTab,
                constraints: constraints,
                startNewPlaylistOnTap: startNewPlaylistOnTap,
              ),
      ),
    );
  }
}
