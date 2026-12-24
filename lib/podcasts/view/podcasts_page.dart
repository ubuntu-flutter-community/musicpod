import 'package:flutter/material.dart';

import '../../common/view/header_bar.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import 'podcasts_collection_body.dart';

class PodcastsPage extends StatelessWidget {
  const PodcastsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: isMobile ? null : HeaderBar(title: Text(context.l10n.podcasts)),
    body: const PodcastsCollectionBody(),
  );
}
