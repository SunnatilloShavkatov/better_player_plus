import 'dart:async';

import 'dart:io';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/pages/auto_fullscreen_orientation_page.dart';
import 'package:better_player_example/pages/basic_player_page.dart';
import 'package:better_player_example/pages/cache_page.dart';
import 'package:better_player_example/pages/clearkey_page.dart';
import 'package:better_player_example/pages/controller_controls_page.dart';
import 'package:better_player_example/pages/controls_always_visible_page.dart';
import 'package:better_player_example/pages/controls_configuration_page.dart';
import 'package:better_player_example/pages/custom_controls/change_player_theme_page.dart';
import 'package:better_player_example/pages/dash_page.dart';
import 'package:better_player_example/pages/drm_page.dart';
import 'package:better_player_example/pages/event_listener_page.dart';
import 'package:better_player_example/pages/fade_placeholder_page.dart';
import 'package:better_player_example/pages/hls_audio_page.dart';
import 'package:better_player_example/pages/hls_subtitles_page.dart';
import 'package:better_player_example/pages/hls_tracks_page.dart';
import 'package:better_player_example/pages/memory_player_page.dart';
import 'package:better_player_example/pages/normal_player_page.dart';
import 'package:better_player_example/pages/notification_player_page.dart';
import 'package:better_player_example/pages/overridden_aspect_ratio_page.dart';
import 'package:better_player_example/pages/overriden_duration_page.dart';
import 'package:better_player_example/pages/picture_in_picture_page.dart';
import 'package:better_player_example/pages/placeholder_until_play_page.dart';
import 'package:better_player_example/pages/playlist_page.dart';
import 'package:better_player_example/pages/resolutions_page.dart';
import 'package:better_player_example/pages/reusable_video_list/reusable_video_list_page.dart';
import 'package:better_player_example/pages/rotation_and_fit_page.dart';
import 'package:better_player_example/pages/subtitles_page.dart';
import 'package:better_player_example/pages/video_list/video_list_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  @override
  void initState() {
    // The web has no file system.
    if (!kIsWeb) {
      unawaited(_saveAssetSubtitleToFile());
      unawaited(_saveAssetVideoToFile());
      unawaited(_saveAssetEncryptVideoToFile());
      unawaited(_saveLogoToFile());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Better Player Example')),
    body: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        children: [
          const SizedBox(height: 8),
          Image.asset('assets/logo.png', height: 200, width: 200),
          const Text(
            'Welcome to Better Player example app. Click on any element below to see example.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...buildExampleElementWidgets(),
        ],
      ),
    ),
  );

  List<Widget> buildExampleElementWidgets() => [
    _buildExampleElementWidget('Basic player', () {
      unawaited(_navigateToPage(const BasicPlayerPage()));
    }),
    _buildExampleElementWidget('Normal player', () {
      unawaited(_navigateToPage(const NormalPlayerPage()));
    }),
    _buildExampleElementWidget('Controls configuration', () {
      unawaited(_navigateToPage(const ControlsConfigurationPage()));
    }),
    _buildExampleElementWidget('Event listener', () {
      unawaited(_navigateToPage(const EventListenerPage()));
    }),
    _buildExampleElementWidget('Subtitles', () {
      unawaited(_navigateToPage(const SubtitlesPage()));
    }),
    _buildExampleElementWidget('Resolutions', () {
      unawaited(_navigateToPage(const ResolutionsPage()));
    }),
    _buildExampleElementWidget('HLS subtitles', () {
      unawaited(_navigateToPage(const HlsSubtitlesPage()));
    }),
    _buildExampleElementWidget('HLS tracks', () {
      unawaited(_navigateToPage(const HlsTracksPage()));
    }),
    _buildExampleElementWidget('HLS Audio', () {
      unawaited(_navigateToPage(const HlsAudioPage()));
    }),
    _buildExampleElementWidget('Cache', () {
      unawaited(_navigateToPage(const CachePage()));
    }),
    _buildExampleElementWidget('Playlist', () {
      unawaited(_navigateToPage(const PlaylistPage()));
    }),
    _buildExampleElementWidget('Video in list', () {
      unawaited(_navigateToPage(const VideoListPage()));
    }),
    _buildExampleElementWidget('Rotation and fit', () {
      unawaited(_navigateToPage(const RotationAndFitPage()));
    }),
    _buildExampleElementWidget('Memory player', () {
      unawaited(_navigateToPage(const MemoryPlayerPage()));
    }),
    _buildExampleElementWidget('Controller controls', () {
      unawaited(_navigateToPage(const ControllerControlsPage()));
    }),
    _buildExampleElementWidget('Auto fullscreen orientation', () {
      unawaited(_navigateToPage(const AutoFullscreenOrientationPage()));
    }),
    _buildExampleElementWidget('Overridden aspect ratio', () {
      unawaited(_navigateToPage(const OverriddenAspectRatioPage()));
    }),
    _buildExampleElementWidget('Notifications player', () {
      unawaited(_navigateToPage(const NotificationPlayerPage()));
    }),
    _buildExampleElementWidget('Reusable video list', () {
      unawaited(_navigateToPage(const ReusableVideoListPage()));
    }),
    _buildExampleElementWidget('Fade placeholder', () {
      unawaited(_navigateToPage(const FadePlaceholderPage()));
    }),
    _buildExampleElementWidget('Placeholder until play', () {
      unawaited(_navigateToPage(const PlaceholderUntilPlayPage()));
    }),
    _buildExampleElementWidget('Change player theme', () {
      unawaited(_navigateToPage(const ChangePlayerThemePage()));
    }),
    _buildExampleElementWidget('Overridden duration', () {
      unawaited(_navigateToPage(const OverriddenDurationPage()));
    }),
    _buildExampleElementWidget('Picture in Picture', () {
      unawaited(_navigateToPage(const PictureInPicturePage()));
    }),
    _buildExampleElementWidget('Controls always visible', () {
      unawaited(_navigateToPage(const ControlsAlwaysVisiblePage()));
    }),
    // DRM works on Android and iOS only.
    if (!kIsWeb && defaultTargetPlatform != TargetPlatform.macOS) ...[
      _buildExampleElementWidget('DRM', () {
        unawaited(_navigateToPage(const DrmPage()));
      }),
      _buildExampleElementWidget('ClearKey DRM', () {
        unawaited(_navigateToPage(const ClearKeyPage()));
      }),
    ],
    _buildExampleElementWidget('DASH', () {
      unawaited(_navigateToPage(const DashPage()));
    }),
  ];

  Widget _buildExampleElementWidget(String name, Function onClicked) => Material(
    child: InkWell(
      onTap: onClicked as void Function()?,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(name, style: const TextStyle(fontSize: 16)),
          ),
          const Divider(),
        ],
      ),
    ),
  );

  Future<void> _navigateToPage(Widget routeWidget) =>
      Navigator.push(context, MaterialPageRoute(builder: (context) => routeWidget));

  ///Save subtitles to file, so we can use it later
  Future<void> _saveAssetSubtitleToFile() async {
    final String content = await rootBundle.loadString('assets/example_subtitles.srt');
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/example_subtitles.srt');
    await file.writeAsString(content);
  }

  ///Save video to file, so we can use it later
  Future<void> _saveAssetVideoToFile() async {
    final content = await rootBundle.load('assets/testvideo.mp4');
    final directory = await getApplicationDocumentsDirectory();
    File('${directory.path}/testvideo.mp4').writeAsBytesSync(content.buffer.asUint8List());
  }

  Future<void> _saveAssetEncryptVideoToFile() async {
    final content = await rootBundle.load('assets/${Constants.fileTestVideoEncryptUrl}');
    final directory = await getApplicationDocumentsDirectory();
    File('${directory.path}/${Constants.fileTestVideoEncryptUrl}').writeAsBytesSync(content.buffer.asUint8List());
  }

  ///Save logo to file, so we can use it later
  Future<void> _saveLogoToFile() async {
    final content = await rootBundle.load('assets/${Constants.logo}');
    final directory = await getApplicationDocumentsDirectory();
    File('${directory.path}/${Constants.logo}').writeAsBytesSync(content.buffer.asUint8List());
  }
}
