import 'package:flutter/material.dart';

import '../../common/view/header_bar.dart';
import '../../search/view/musicpod_search_bar.dart';
import 'radio_lib_page.dart';

class RadioPage extends StatelessWidget {
  const RadioPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    appBar: HeaderBar(title: MusicPodSearchBar()),
    body: RadioLibPage(),
  );
}
