import 'package:flutter/material.dart';

import '../../common/view/audio_page_type.dart';

class MasterItem {
  const MasterItem({
    required this.titleBuilder,
    this.subtitleBuilder,
    required this.iconBuilder,
    required this.pageId,
    required this.location,
    required this.audioPageType,
  });

  final WidgetBuilder titleBuilder;
  final WidgetBuilder? subtitleBuilder;
  final Widget Function(bool selected) iconBuilder;
  final String pageId;
  final String location;
  final AudioPageType audioPageType;
}
