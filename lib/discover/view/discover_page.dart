import 'package:flutter/material.dart';

import '../../common/view/header_bar.dart';
import 'discover_body.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Scaffold(appBar: HeaderBar(), body: DiscoverBody());
}
