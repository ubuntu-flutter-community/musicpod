import 'package:flutter/material.dart';

import '../../common/view/header_bar.dart';
import '../../extensions/platform_x.dart';
import '../../search/view/musicpod_search_bar.dart';
import 'radio_lib_page.dart';

class RadioPage extends StatelessWidget {
  const RadioPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: isMobile ? null : const HeaderBar(title: MusicPodSearchBar()),
    body: SafeArea(
      top: isMobile,
      bottom: false,
      left: false,
      right: false,
      child: const RadioLibPage(),
    ),
  );
}
