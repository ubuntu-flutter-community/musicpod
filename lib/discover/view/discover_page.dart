import 'package:flutter/material.dart';

import '../../common/view/header_bar.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import '../../search/view/musicpod_search_bar.dart';
import 'discover_body.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: isMobile
        ? null
        : context.showMasterPanel
        ? const HeaderBar(title: MusicPodSearchBar(), showSearchBar: false)
        : HeaderBar(title: Text(context.l10n.discover)),
    body: const DiscoverBody(),
  );
}
