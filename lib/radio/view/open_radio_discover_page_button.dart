import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../extensions/build_context_x.dart';
import '../data/radio_discover_filter.dart';
import '../manager/radio_discover_manager.dart';

import '../../app/app_router.dart';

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
      ref.read(routerProvider).pushUnique(AppRoutes.radioDiscover);
    },
    child: Text(context.l10n.discover),
  );
}
