import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';

enum AudioType {
  local,
  radio,
  podcast;

  String localize(AppLocalizations l10n) => switch (this) {
    local => l10n.localAudio,
    radio => l10n.radio,
    podcast => l10n.podcast,
  };

  String localizeShort(AppLocalizations l10n) => switch (this) {
    local => l10n.local,
    radio => l10n.radio,
    podcast => l10n.podcast,
  };

  String localizedBackupName(AppLocalizations l10n) => switch (this) {
    local => l10n.pinnedAlbumsAndPlaylists,
    radio => l10n.starredStations,
    podcast => l10n.podcastSubscriptions,
  };

  IconData iconData(AppIcons icons) => switch (this) {
    local => icons.localAudio,
    radio => icons.radio,
    podcast => icons.podcast,
  };

  IconData selectedIconData(AppIcons icons) => switch (this) {
    local => icons.localAudioFilled,
    radio => icons.radioFilled,
    podcast => icons.podcastFilled,
  };

  static AudioType? fromString(String type) => switch (type) {
    'local' => local,
    'radio' => radio,
    'podcast' => podcast,
    _ => null,
  };
}
