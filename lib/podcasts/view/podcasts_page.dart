import 'package:flutter/material.dart';

import '../../common/view/header_bar.dart';
import '../../extensions/platform_x.dart';
import '../../search/view/musicpod_search_bar.dart';
import 'podcasts_collection_body.dart';

class PodcastsPage extends StatelessWidget {
  const PodcastsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: isMobile
        ? null
        : const HeaderBar(titleSpacing: 0, title: MusicPodSearchBar()),
    body: SafeArea(
      top: isMobile,
      bottom: false,
      left: false,
      right: false,
      child: const PodcastsCollectionBody(),
    ),
  );
}
