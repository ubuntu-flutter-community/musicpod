import 'package:flutter/material.dart';

import '../../common/view/header_bar.dart';
import '../../search/view/musicpod_search_bar.dart';
import 'podcasts_collection_body.dart';

class PodcastsPage extends StatelessWidget {
  const PodcastsPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    appBar: HeaderBar(titleSpacing: 0, title: MusicPodSearchBar()),
    body: PodcastsCollectionBody(),
  );
}
