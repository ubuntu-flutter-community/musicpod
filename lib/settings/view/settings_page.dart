import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scroll_to_index/scroll_to_index.dart';

import '../../common/view/header_bar.dart';
import '../../common/theme/app_dimens.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';

import '../manager/settings_manager.dart';
import 'about_section.dart';
import 'expose_online_section.dart';
import 'local_audio_section.dart';
import 'lyrics_section.dart';
import 'podcast_section.dart';
import 'radio_section.dart';
import 'reset_section.dart';
import 'resource_section.dart';
import 'theme_section.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final AutoScrollController _scrollController = AutoScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollController.scrollToIndex(
        ref.read(settingsScrollIndexProvider),
        preferPosition: AutoScrollPosition.begin,
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    _scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const maxListViewWidth = 900;
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPaddinValue = width > maxListViewWidth
        ? (width - maxListViewWidth) / 2
        : 0;
    final titleWidget = Text(context.l10n.settings);

    return Scaffold(
      appBar: isMobile ? null : HeaderBar(title: titleWidget),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          if (isMobile) SliverHeaderBar(title: titleWidget),
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPaddinValue.toDouble(),
            ),
            sliver: SliverList.list(
              children:
                  const [
                        ThemeSection(),
                        PodcastSection(),
                        LocalAudioSection(),
                        RadioSection(),
                        ExposeOnlineSection(),
                        ResourceSection(),
                        ResetSection(),
                        LyricsSection(),
                        AboutSection(),
                      ]
                      .mapIndexed(
                        (i, e) => AutoScrollTag(
                          key: ValueKey(i),
                          controller: _scrollController,
                          index: i,
                          child: Padding(
                            padding: const EdgeInsets.only(
                              bottom: A.largeSpacing,
                              left: A.largeSpacing,
                              right: A.largeSpacing,
                            ),
                            child: e,
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
