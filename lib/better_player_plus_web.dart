import 'package:better_player_plus/src/video_player/video_player_platform_interface.dart';
import 'package:better_player_plus/src/web/web_video_player_platform.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';

/// Registers the web implementation. Called by the code Flutter generates for web builds.
class BetterPlayerPlusWeb {
  const new _();

  static void registerWith(Registrar registrar) {
    VideoPlayerPlatform.instance = WebVideoPlayerPlatform();
  }
}
