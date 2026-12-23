import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gtk/gtk.dart';
import 'package:system_theme/system_theme.dart';
import 'package:yaru/yaru.dart';

import '../../extensions/platform_x.dart';
import '../play_path_manager.dart';
import 'musicpod_material_app.dart';

class MusicPod extends ConsumerWidget {
  const MusicPod({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isLinux) {
      return GtkApplication(
        onCommandLine: (args) => unawaited(
          ref.read(playPathManagerProvider.notifier).playPath(args.firstOrNull),
        ),
        child: YaruTheme(
          builder: (context, yaru, _) => MusicPodMaterialApp(yaruTheme: yaru),
        ),
      );
    }

    return SystemThemeBuilder(
      builder: (context, systemAccent) =>
          MusicPodMaterialApp(systemAccent: systemAccent.accent),
    );
  }
}
