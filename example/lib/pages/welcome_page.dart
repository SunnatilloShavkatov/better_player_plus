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
import 'package:better_player_example/widgets/example_page.dart';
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
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ExamplePage.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [const _Header(), for (final section in _sections) _SectionCard(section)],
              ),
            ),
          ),
        ],
      ),
    ),
  );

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

bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
bool get _isMobile => _isAndroid || (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

/// Examples by topic. An example which the current platform does not support is left out.
final List<_Section> _sections = [
  _Section('Getting started', [
    _Example(
      Icons.play_circle_outline,
      'Basic player',
      'One line, from a URL or a file',
      (_) => const BasicPlayerPage(),
    ),
    _Example(Icons.loop, 'Normal player', 'Autoplay and loop', (_) => const NormalPlayerPage()),
    _Example(Icons.memory, 'Memory player', 'Video from bytes', (_) => const MemoryPlayerPage()),
    _Example(Icons.subtitles_outlined, 'Subtitles', 'Subtitles from a file', (_) => const SubtitlesPage()),
    _Example(Icons.high_quality_outlined, 'Resolutions', '360p, 720p and 1080p', (_) => const ResolutionsPage()),
  ]),
  _Section('Streaming', [
    _Example(Icons.video_settings, 'HLS tracks', 'Select the video quality', (_) => const HlsTracksPage()),
    _Example(Icons.audiotrack_outlined, 'HLS audio', 'Select the audio track', (_) => const HlsAudioPage()),
    _Example(Icons.closed_caption_outlined, 'HLS subtitles', 'Select the language', (_) => const HlsSubtitlesPage()),
    if (_isAndroid) _Example(Icons.stream, 'DASH', 'Tracks, audio and subtitles', (_) => const DashPage()),
    if (_isMobile) _Example(Icons.download_outlined, 'Cache', 'Play without internet', (_) => const CachePage()),
  ]),
  _Section('Lists', [
    _Example(Icons.playlist_play, 'Playlist', 'Videos one after another', (_) => const PlaylistPage()),
    _Example(Icons.view_agenda_outlined, 'Video in list', 'Plays the visible item', (_) => const VideoListPage()),
    _Example(
      Icons.recycling,
      'Reusable video list',
      'Three players for all items',
      (_) => const ReusableVideoListPage(),
    ),
  ]),
  _Section('Controls', [
    _Example(
      Icons.tune,
      'Controls configuration',
      'Colors, icons and buttons',
      (_) => const ControlsConfigurationPage(),
    ),
    _Example(
      Icons.palette_outlined,
      'Player theme',
      'Material, Cupertino, custom',
      (_) => const ChangePlayerThemePage(),
    ),
    _Example(
      Icons.push_pin_outlined,
      'Controls always visible',
      'Never hide the controls',
      (_) => const ControlsAlwaysVisiblePage(),
    ),
    _Example(
      Icons.gamepad_outlined,
      'Controller controls',
      'Play and pause from code',
      (_) => const ControllerControlsPage(),
    ),
    _Example(Icons.bolt_outlined, 'Event listener', 'All events of the player', (_) => const EventListenerPage()),
  ]),
  _Section('Display', [
    _Example(
      Icons.screen_rotation_outlined,
      'Auto fullscreen orientation',
      'Follows the video size',
      (_) => const AutoFullscreenOrientationPage(),
    ),
    _Example(
      Icons.rotate_90_degrees_ccw_outlined,
      'Rotation and fit',
      'Rotated by 90 degrees',
      (_) => const RotationAndFitPage(),
    ),
    _Example(
      Icons.aspect_ratio,
      'Overridden aspect ratio',
      '1:1 instead of 16:9',
      (_) => const OverriddenAspectRatioPage(),
    ),
    _Example(
      Icons.timer_outlined,
      'Overridden duration',
      'Only the first 10 seconds',
      (_) => const OverriddenDurationPage(),
    ),
    _Example(
      Icons.image_outlined,
      'Placeholder until play',
      'Image before the start',
      (_) => const PlaceholderUntilPlayPage(),
    ),
    _Example(Icons.gradient, 'Fade placeholder', 'Image which fades out', (_) => const FadePlaceholderPage()),
  ]),
  _Section('System', [
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.macOS)
      _Example(
        Icons.picture_in_picture_alt,
        'Picture in Picture',
        'Small window above other apps',
        (_) => const PictureInPicturePage(),
      ),
    if (_isMobile) ...[
      _Example(
        Icons.notifications_outlined,
        'Notification player',
        'Controls in the notification',
        (_) => const NotificationPlayerPage(),
      ),
      _Example(Icons.lock_outline, 'DRM', 'Widevine or FairPlay', (_) => const DrmPage()),
    ],
    if (_isAndroid)
      _Example(Icons.key_outlined, 'ClearKey DRM', 'File, network and memory', (_) => const ClearKeyPage()),
  ]),
];

class _Section {
  const _Section(this.title, this.examples);

  final String title;
  final List<_Example> examples;
}

class _Example {
  const _Example(this.icon, this.title, this.subtitle, this.builder);

  final IconData icon;
  final String title;
  final String subtitle;
  final WidgetBuilder builder;
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset('assets/${Constants.logo}', height: 64, width: 64),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Better Player Plus', style: theme.textTheme.headlineSmall),
              Text(
                'Select an example',
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard(this.section);

  final _Section section;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    // A platform can support none of the examples of a section.
    if (section.examples.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
          child: Text(section.title, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
        ),
        Card(
          child: Column(
            children: [
              for (final example in section.examples)
                ListTile(
                  leading: Icon(example.icon, color: theme.colorScheme.primary),
                  title: Text(example.title),
                  subtitle: Text(example.subtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: example.builder)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
