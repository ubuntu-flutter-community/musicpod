import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:yaru/yaru.dart';

import '../../extensions/platform_x.dart';

enum IconSet {
  yaru,
  cupertino,
  material;

  static IconSet get platformDefault {
    if (isLinux) return yaru;
    if (isMacOS || isIOS) return cupertino;
    return material;
  }

  static int get platformDefaultIndex => platformDefault.index;
}

@immutable
class AppIcons extends ThemeExtension<AppIcons> {
  const AppIcons({
    required this.iconSet,
    required this.chevron,
    required this.stop,
    required this.stopFilled,
    required this.show,
    required this.showLyrics,
    required this.hideLyrics,
    required this.hide,
    required this.dropdown,
    required this.color,
    required this.home,
    required this.homeFilled,
    required this.image,
    required this.imageFilled,
    required this.warning,
    required this.menu,
    required this.export,
    required this.import,
    required this.materialSidebar,
    required this.sidebar,
    required this.updateAvailable,
    required this.remove,
    required this.check,
    required this.musicNote,
    required this.artist,
    required this.album,
    required this.external,
    required this.starFilled,
    required this.star,
    required this.offline,
    required this.cloud,
    required this.pause,
    required this.playFilled,
    required this.upload,
    required this.download,
    required this.downloadFilled,
    required this.podcast,
    required this.podcastFilled,
    required this.radio,
    required this.radioFilled,
    required this.localAudio,
    required this.localAudioFilled,
    required this.copy,
    required this.explore,
    required this.drag,
    required this.settings,
    required this.settingsFilled,
    required this.addToLibrary,
    required this.createPlaylist,
    required this.removeFromLibrary,
    required this.refresh,
    required this.replay,
    required this.speakerLowFilled,
    required this.speakerMediumFilled,
    required this.speakerHighFilled,
    required this.speakerMutedFilled,
    required this.fullWindowExit,
    required this.fullWindow,
    required this.fullScreenExit,
    required this.fullScreen,
    required this.repeatSingle,
    required this.repeatAll,
    required this.shuffle,
    required this.levelMiddle,
    required this.levelHigh,
    required this.levelLow,
    required this.skipBackward,
    required this.skipForward,
    required this.goBack,
    required this.goNext,
    required this.forward30,
    required this.backward10,
    required this.goUp,
    required this.share,
    required this.startPlayList,
    required this.playlist,
    required this.pen,
    required this.pin,
    required this.pinFilled,
    required this.heart,
    required this.heartFilled,
    required this.globe,
    required this.imageMissing,
    required this.imageMissingFilled,
    required this.plus,
    required this.search,
    required this.clear,
    required this.viewMore,
    required this.close,
    required this.list,
    required this.grid,
    required this.move,
    required this.autoScrollOn,
    required this.materialAscending,
    required this.ascending,
    required this.descending,
    required this.info,
    required this.clearAll,
    required this.insertIntoQueue,
    required this.sleep,
    required this.sleepFilled,
    required this.markAllRead,
    required this.radioHistory,
    required this.cast,
    required this.castConnected,
  });

  factory AppIcons.fromIconSet(IconSet iconSet, {bool? mobile}) {
    final useMobile = mobile ?? isMobile;
    return switch (iconSet) {
      IconSet.yaru => yaru,
      IconSet.cupertino => useMobile ? _cupertinoMobile : _cupertinoDesktop,
      IconSet.material => useMobile ? _materialMobile : _materialDesktop,
    };
  }

  static AppIcons get platformDefault =>
      AppIcons.fromIconSet(IconSet.platformDefault);

  static const AppIcons yaru = AppIcons(
    iconSet: IconSet.yaru,
    chevron: YaruIcons.pan_end,
    stop: YaruIcons.stop,
    stopFilled: YaruIcons.media_stop,
    show: YaruIcons.eye,
    showLyrics: YaruIcons.chat_bubble_filled,
    hideLyrics: YaruIcons.chat_bubble,
    hide: YaruIcons.hide,
    dropdown: YaruIcons.pan_down,
    color: YaruIcons.color_select,
    home: YaruIcons.home,
    homeFilled: YaruIcons.home_filled,
    image: YaruIcons.image,
    imageFilled: YaruIcons.image_filled,
    warning: YaruIcons.warning_filled,
    menu: YaruIcons.menu,
    export: YaruIcons.arrow_down_outlined,
    import: YaruIcons.arrow_up_outlined,
    materialSidebar: Icons.menu_rounded,
    sidebar: YaruIcons.sidebar,
    updateAvailable: YaruIcons.update_available,
    remove: YaruIcons.trash,
    check: YaruIcons.checkmark,
    musicNote: YaruIcons.music_note,
    artist: YaruIcons.music_artist,
    album: YaruIcons.disk,
    external: YaruIcons.external_link,
    starFilled: YaruIcons.star_filled,
    star: YaruIcons.star,
    offline: YaruIcons.network_offline,
    cloud: YaruIcons.cloud,
    pause: YaruIcons.media_pause,
    playFilled: YaruIcons.media_play,
    upload: YaruIcons.arrow_up_outlined,
    download: YaruIcons.download,
    downloadFilled: YaruIcons.download_filled,
    podcast: YaruIcons.podcast,
    podcastFilled: YaruIcons.podcast_filled,
    radio: YaruIcons.radio,
    radioFilled: YaruIcons.radio_filled,
    localAudio: YaruIcons.drive_harddisk,
    localAudioFilled: YaruIcons.drive_harddisk_filled,
    copy: YaruIcons.copy,
    explore: YaruIcons.compass,
    drag: YaruIcons.drag_handle,
    settings: YaruIcons.settings,
    settingsFilled: YaruIcons.settings_filled,
    addToLibrary: YaruIcons.plus,
    createPlaylist: YaruIcons.plus,
    removeFromLibrary: YaruIcons.minus,
    refresh: YaruIcons.refresh,
    replay: YaruIcons.revert,
    speakerLowFilled: YaruIcons.speaker_low_filled,
    speakerMediumFilled: YaruIcons.speaker_medium_filled,
    speakerHighFilled: YaruIcons.speaker_high_filled,
    speakerMutedFilled: YaruIcons.speaker_muted_filled,
    fullWindowExit: YaruIcons.arrow_down,
    fullWindow: YaruIcons.arrow_up,
    fullScreenExit: YaruIcons.fullscreen_exit,
    fullScreen: YaruIcons.fullscreen,
    repeatSingle: YaruIcons.repeat_single,
    repeatAll: YaruIcons.repeat,
    shuffle: YaruIcons.shuffle,
    levelMiddle: YaruIcons.meter_middle,
    levelHigh: YaruIcons.meter_three_quarter,
    levelLow: YaruIcons.meter_quarter,
    skipBackward: YaruIcons.skip_backward,
    skipForward: YaruIcons.skip_forward,
    goBack: YaruIcons.go_previous,
    goNext: YaruIcons.go_next,
    forward30: YaruIcons.redo,
    backward10: YaruIcons.undo,
    goUp: YaruIcons.go_up,
    share: YaruIcons.share,
    startPlayList: YaruIcons.playlist_play,
    playlist: YaruIcons.playlist,
    pen: YaruIcons.pen,
    pin: YaruIcons.pin,
    pinFilled: YaruIcons.pin,
    heart: YaruIcons.heart,
    heartFilled: YaruIcons.heart_filled,
    globe: YaruIcons.globe,
    imageMissing: YaruIcons.image_missing,
    imageMissingFilled: YaruIcons.image_missing_filled,
    plus: YaruIcons.plus,
    search: YaruIcons.search,
    clear: YaruIcons.edit_clear,
    viewMore: YaruIcons.view_more,
    close: YaruIcons.window_close,
    list: YaruIcons.unordered_list,
    grid: YaruIcons.app_grid,
    move: YaruIcons.ordered_list,
    autoScrollOn: YaruIcons.go_jump,
    materialAscending: Icons.sort_rounded,
    ascending: YaruIcons.sort_ascending,
    descending: YaruIcons.sort_descending,
    info: YaruIcons.information,
    clearAll: YaruIcons.edit_clear_all,
    insertIntoQueue: YaruIcons.playlist_play,
    sleep: YaruIcons.clear_night,
    sleepFilled: YaruIcons.clear_night_filled,
    markAllRead: YaruIcons.ok_filled,
    radioHistory: YaruIcons.music_history,
    cast: Icons.cast_rounded,
    castConnected: Icons.cast_connected_rounded,
  );

  static const AppIcons _cupertinoDesktop = AppIcons._cupertino(
    localAudio: CupertinoIcons.device_laptop,
    localAudioFilled: CupertinoIcons.device_laptop,
  );

  static const AppIcons _cupertinoMobile = AppIcons._cupertino(
    localAudio: CupertinoIcons.device_phone_portrait,
    localAudioFilled: CupertinoIcons.device_phone_portrait,
  );

  const AppIcons._cupertino({
    required this.localAudio,
    required this.localAudioFilled,
  }) : iconSet = IconSet.cupertino,
       chevron = CupertinoIcons.chevron_right,
       stop = CupertinoIcons.stop,
       stopFilled = CupertinoIcons.stop_fill,
       show = CupertinoIcons.eye,
       showLyrics = CupertinoIcons.chat_bubble_text_fill,
       hideLyrics = CupertinoIcons.chat_bubble_text,
       hide = CupertinoIcons.eye_slash,
       dropdown = CupertinoIcons.chevron_down,
       color = CupertinoIcons.color_filter,
       home = CupertinoIcons.home,
       homeFilled = CupertinoIcons.home,
       image = CupertinoIcons.photo,
       imageFilled = CupertinoIcons.photo_fill,
       warning = CupertinoIcons.exclamationmark_triangle_fill,
       menu = CupertinoIcons.bars,
       export = CupertinoIcons.arrow_down,
       import = CupertinoIcons.arrow_up,
       materialSidebar = Icons.menu_rounded,
       sidebar = CupertinoIcons.sidebar_left,
       updateAvailable = CupertinoIcons.arrow_up_circle,
       remove = CupertinoIcons.trash,
       check = CupertinoIcons.check_mark,
       musicNote = CupertinoIcons.double_music_note,
       artist = CupertinoIcons.music_albums,
       album = CupertinoIcons.circle,
       external = CupertinoIcons.link,
       starFilled = CupertinoIcons.star_fill,
       star = CupertinoIcons.star,
       offline = CupertinoIcons.wifi_slash,
       cloud = CupertinoIcons.cloud,
       pause = CupertinoIcons.pause,
       playFilled = CupertinoIcons.play_fill,
       upload = CupertinoIcons.up_arrow,
       download = CupertinoIcons.down_arrow,
       downloadFilled = CupertinoIcons.down_arrow,
       podcast = CupertinoIcons.mic,
       podcastFilled = CupertinoIcons.mic_fill,
       radio = CupertinoIcons.antenna_radiowaves_left_right,
       radioFilled = CupertinoIcons.antenna_radiowaves_left_right,
       copy = CupertinoIcons.doc_on_clipboard,
       explore = CupertinoIcons.compass,
       drag = CupertinoIcons.move,
       settings = CupertinoIcons.settings,
       settingsFilled = CupertinoIcons.settings,
       addToLibrary = CupertinoIcons.plus,
       createPlaylist = CupertinoIcons.rectangle_stack_fill_badge_plus,
       removeFromLibrary = CupertinoIcons.minus,
       refresh = CupertinoIcons.refresh,
       replay = CupertinoIcons.arrow_counterclockwise_circle,
       speakerLowFilled = CupertinoIcons.volume_off,
       speakerMediumFilled = CupertinoIcons.volume_down,
       speakerHighFilled = CupertinoIcons.volume_up,
       speakerMutedFilled = CupertinoIcons.volume_off,
       fullWindowExit = CupertinoIcons.arrow_down,
       fullWindow = CupertinoIcons.arrow_up,
       fullScreenExit = CupertinoIcons.fullscreen_exit,
       fullScreen = CupertinoIcons.fullscreen,
       repeatSingle = CupertinoIcons.repeat_1,
       repeatAll = CupertinoIcons.repeat,
       shuffle = CupertinoIcons.shuffle,
       levelMiddle = CupertinoIcons.speedometer,
       levelHigh = CupertinoIcons.speedometer,
       levelLow = CupertinoIcons.speedometer,
       skipBackward = CupertinoIcons.backward_end,
       skipForward = CupertinoIcons.forward_end,
       goBack = CupertinoIcons.back,
       goNext = CupertinoIcons.forward,
       forward30 = CupertinoIcons.goforward_30,
       backward10 = CupertinoIcons.gobackward_10,
       goUp = CupertinoIcons.up_arrow,
       share = CupertinoIcons.share,
       startPlayList = CupertinoIcons.play_circle,
       playlist = CupertinoIcons.music_note_list,
       pen = CupertinoIcons.pen,
       pin = CupertinoIcons.pin,
       pinFilled = CupertinoIcons.pin_fill,
       heart = CupertinoIcons.heart,
       heartFilled = CupertinoIcons.heart_fill,
       globe = CupertinoIcons.globe,
       imageMissing = CupertinoIcons.question_diamond,
       imageMissingFilled = CupertinoIcons.question_diamond_fill,
       plus = CupertinoIcons.plus,
       search = CupertinoIcons.search,
       clear = CupertinoIcons.clear,
       viewMore = CupertinoIcons.ellipsis_vertical,
       close = CupertinoIcons.clear,
       list = CupertinoIcons.list_bullet,
       grid = CupertinoIcons.square_grid_3x2_fill,
       move = CupertinoIcons.move,
       autoScrollOn = CupertinoIcons.arrow_right_to_line,
       materialAscending = Icons.sort_rounded,
       ascending = CupertinoIcons.sort_up,
       descending = CupertinoIcons.sort_down,
       info = CupertinoIcons.info,
       clearAll = CupertinoIcons.paintbrush,
       insertIntoQueue = CupertinoIcons.play_circle,
       sleep = CupertinoIcons.moon,
       sleepFilled = CupertinoIcons.moon_fill,
       markAllRead = CupertinoIcons.check_mark_circled_solid,
       radioHistory = CupertinoIcons.clock,
       cast = Icons.cast_rounded,
       castConnected = Icons.cast_connected_rounded;

  static const AppIcons _materialDesktop = AppIcons._material(
    localAudio: Icons.computer_rounded,
    localAudioFilled: Icons.computer_rounded,
  );

  static const AppIcons _materialMobile = AppIcons._material(
    localAudio: Icons.phone_android_outlined,
    localAudioFilled: Icons.phone_android_rounded,
  );

  const AppIcons._material({
    required this.localAudio,
    required this.localAudioFilled,
  }) : iconSet = IconSet.material,
       chevron = Icons.chevron_right_rounded,
       stop = Icons.stop_rounded,
       stopFilled = Icons.stop_rounded,
       show = Icons.remove_red_eye_outlined,
       showLyrics = Icons.chat_bubble,
       hideLyrics = Icons.chat_bubble_outline,
       hide = Icons.visibility_off_outlined,
       dropdown = Icons.arrow_drop_down_rounded,
       color = Icons.color_lens_rounded,
       home = Icons.home_outlined,
       homeFilled = Icons.home_rounded,
       image = Icons.image_outlined,
       imageFilled = Icons.image_rounded,
       warning = Icons.warning_rounded,
       menu = Icons.menu_rounded,
       export = Icons.arrow_downward,
       import = Icons.arrow_upward,
       materialSidebar = Icons.menu_rounded,
       sidebar = Icons.menu_rounded,
       updateAvailable = Icons.arrow_circle_up_rounded,
       remove = Icons.delete_outline_rounded,
       check = Icons.check_rounded,
       musicNote = Icons.music_note_rounded,
       artist = Icons.interpreter_mode_outlined,
       album = Icons.album_rounded,
       external = Icons.link_rounded,
       starFilled = Icons.star_rounded,
       star = Icons.star_outline_rounded,
       offline = Icons.offline_bolt_rounded,
       cloud = Icons.cloud_outlined,
       pause = Icons.pause_rounded,
       playFilled = Icons.play_arrow_rounded,
       upload = Icons.upload_outlined,
       download = Icons.download_outlined,
       downloadFilled = Icons.download_rounded,
       podcast = Icons.podcasts_outlined,
       podcastFilled = Icons.podcasts_rounded,
       radio = Icons.radio_outlined,
       radioFilled = Icons.radio_rounded,
       copy = Icons.copy_rounded,
       explore = Icons.explore_rounded,
       drag = Icons.drag_handle_rounded,
       settings = Icons.settings_outlined,
       settingsFilled = Icons.settings,
       addToLibrary = Icons.add,
       createPlaylist = Icons.playlist_add_rounded,
       removeFromLibrary = Icons.remove,
       refresh = Icons.refresh_rounded,
       replay = Icons.undo,
       speakerLowFilled = Icons.volume_down_rounded,
       speakerMediumFilled = Icons.volume_down_rounded,
       speakerHighFilled = Icons.volume_up_rounded,
       speakerMutedFilled = Icons.volume_off_rounded,
       fullWindowExit = Icons.arrow_downward_rounded,
       fullWindow = Icons.arrow_upward_rounded,
       fullScreenExit = Icons.fullscreen_exit_rounded,
       fullScreen = Icons.fullscreen_rounded,
       repeatSingle = Icons.repeat_one_rounded,
       repeatAll = Icons.repeat_rounded,
       shuffle = Icons.shuffle_rounded,
       levelMiddle = Icons.speed_rounded,
       levelHigh = Icons.speed_rounded,
       levelLow = Icons.speed_rounded,
       skipBackward = Icons.skip_previous_rounded,
       skipForward = Icons.skip_next_rounded,
       goBack = Icons.arrow_back_rounded,
       goNext = Icons.arrow_forward_rounded,
       forward30 = Icons.forward_30_rounded,
       backward10 = Icons.replay_10_rounded,
       goUp = Icons.arrow_upward_rounded,
       share = Icons.share,
       startPlayList = Icons.playlist_play_rounded,
       playlist = Icons.list_rounded,
       pen = Icons.edit_rounded,
       pin = Icons.push_pin_outlined,
       pinFilled = Icons.push_pin_rounded,
       heart = Icons.favorite_outline_rounded,
       heartFilled = Icons.favorite_rounded,
       globe = Icons.language,
       imageMissing = Icons.image_not_supported_outlined,
       imageMissingFilled = Icons.image_not_supported_rounded,
       plus = Icons.add_rounded,
       search = Icons.search_rounded,
       clear = Icons.clear_rounded,
       viewMore = Icons.more_vert_rounded,
       close = Icons.clear_rounded,
       list = Icons.list_rounded,
       grid = Icons.grid_on_rounded,
       move = Icons.move_down_rounded,
       autoScrollOn = Icons.subdirectory_arrow_right_rounded,
       materialAscending = Icons.sort_rounded,
       ascending = Icons.sort_rounded,
       descending = Icons.sort_rounded,
       info = Icons.info_rounded,
       clearAll = Icons.cleaning_services_rounded,
       insertIntoQueue = Icons.playlist_add,
       sleep = Icons.mode_night_rounded,
       sleepFilled = Icons.mode_night_rounded,
       markAllRead = Icons.check_circle,
       radioHistory = Icons.history_rounded,
       cast = Icons.cast_rounded,
       castConnected = Icons.cast_connected_rounded;

  final IconSet iconSet;
  bool get isYaru => iconSet == IconSet.yaru;
  bool get isCupertino => iconSet == IconSet.cupertino;
  final IconData chevron;
  final IconData stop;
  final IconData stopFilled;
  final IconData show;
  final IconData showLyrics;
  final IconData hideLyrics;
  final IconData hide;
  final IconData dropdown;
  final IconData color;
  final IconData home;
  final IconData homeFilled;
  final IconData image;
  final IconData imageFilled;
  final IconData warning;
  final IconData menu;
  final IconData export;
  final IconData import;
  final IconData materialSidebar;
  final IconData sidebar;
  final IconData updateAvailable;
  final IconData remove;
  final IconData check;
  final IconData musicNote;
  final IconData artist;
  final IconData album;
  final IconData external;
  final IconData starFilled;
  final IconData star;
  final IconData offline;
  final IconData cloud;
  final IconData pause;
  final IconData playFilled;
  final IconData upload;
  final IconData download;
  final IconData downloadFilled;
  final IconData podcast;
  final IconData podcastFilled;
  final IconData radio;
  final IconData radioFilled;
  final IconData localAudio;
  final IconData localAudioFilled;
  final IconData copy;
  final IconData explore;
  final IconData drag;
  final IconData settings;
  final IconData settingsFilled;
  final IconData addToLibrary;
  final IconData createPlaylist;
  final IconData removeFromLibrary;
  final IconData refresh;
  final IconData replay;
  final IconData speakerLowFilled;
  final IconData speakerMediumFilled;
  final IconData speakerHighFilled;
  final IconData speakerMutedFilled;
  final IconData fullWindowExit;
  final IconData fullWindow;
  final IconData fullScreenExit;
  final IconData fullScreen;
  final IconData repeatSingle;
  final IconData repeatAll;
  final IconData shuffle;
  final IconData levelMiddle;
  final IconData levelHigh;
  final IconData levelLow;
  final IconData skipBackward;
  final IconData skipForward;
  final IconData goBack;
  final IconData goNext;
  final IconData forward30;
  final IconData backward10;
  final IconData goUp;
  final IconData share;
  final IconData startPlayList;
  final IconData playlist;
  final IconData pen;
  final IconData pin;
  final IconData pinFilled;
  final IconData heart;
  final IconData heartFilled;
  final IconData globe;
  final IconData imageMissing;
  final IconData imageMissingFilled;
  final IconData plus;
  final IconData search;
  final IconData clear;
  final IconData viewMore;
  final IconData close;
  final IconData list;
  final IconData grid;
  final IconData move;
  final IconData autoScrollOn;
  final IconData materialAscending;
  final IconData ascending;
  final IconData descending;
  final IconData info;
  final IconData clearAll;
  final IconData insertIntoQueue;
  final IconData sleep;
  final IconData sleepFilled;
  final IconData markAllRead;
  final IconData radioHistory;
  final IconData cast;
  final IconData castConnected;

  @override
  AppIcons copyWith({IconSet? iconSet}) =>
      iconSet == null ? this : AppIcons.fromIconSet(iconSet);

  @override
  AppIcons lerp(AppIcons? other, double t) {
    if (other is! AppIcons) return this;
    return t < 0.5 ? this : other;
  }
}
