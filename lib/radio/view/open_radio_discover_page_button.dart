import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/page_ids.dart';
import '../../app/routing_manager.dart';
import '../../discover/view/radio_discover_stations_page.dart';
import '../../extensions/build_context_x.dart';
import '../data/radio_discover_filter.dart';
import '../manager/radio_discover_manager.dart';

class OpenRadioSearchButton extends ConsumerWidget {
  const OpenRadioSearchButton({
    super.key,
    this.mode = RadioDiscoverMode.country,
  });

  final RadioDiscoverMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ElevatedButton(
    onPressed: () {
      ref.read(radioDiscoverFilterManagerProvider.notifier).setMode(mode);
      ref
          .read(routingManagerProvider.notifier)
          .push(
            pageId: PageIDs.radioDiscover,
            builder: (_) => const RadioDiscoverStationsPage(),
          );
    },
    child: Text(context.l10n.discover),
  );
}
