import 'package:better_player_example/constants.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class Utils {
  const Utils._();

  static Future<String> getFileUrl(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$fileName';
  }

  /// Subtitles of the example video: read from a file, or from memory on the web, which has no file system.
  static Future<List<BetterPlayerSubtitlesSource>> getExampleSubtitles() async {
    const String name = 'My subtitles';
    if (kIsWeb) {
      return BetterPlayerSubtitlesSource.single(
        type: BetterPlayerSubtitlesSourceType.memory,
        content: await rootBundle.loadString('assets/${Constants.fileExampleSubtitlesUrl}'),
        name: name,
        selectedByDefault: true,
      );
    }
    return BetterPlayerSubtitlesSource.single(
      type: BetterPlayerSubtitlesSourceType.file,
      url: await getFileUrl(Constants.fileExampleSubtitlesUrl),
      name: name,
      selectedByDefault: true,
    );
  }
}
