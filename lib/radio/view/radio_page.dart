import 'package:flutter/material.dart';

import '../../common/view/header_bar.dart';
import '../../extensions/build_context_x.dart';
import '../../extensions/platform_x.dart';
import 'radio_lib_page.dart';

class RadioPage extends StatelessWidget {
  const RadioPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: isMobile ? null : HeaderBar(title: Text(context.l10n.radio)),
    body: const RadioLibPage(),
  );
}
