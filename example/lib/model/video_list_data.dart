import 'package:better_player_example/constants.dart';

class VideoListData {
  VideoListData(this.videoTitle, this.videoDescription, this.videoUrl);
  final String videoTitle;
  final String videoDescription;
  final String videoUrl;
  Duration? lastPosition;
  bool? wasPlaying = false;

  /// [count] items which repeat the sample videos.
  static List<VideoListData> samples(int count) => List.generate(count, (index) {
    final (String title, String description, String url) = _samples[index % _samples.length];
    return VideoListData(title, description, url);
  });

  static const List<(String, String, String)> _samples = [
    ('Big Buck Bunny', 'Clip of the Blender short film, 10 seconds.', Constants.bunnyClipUrl),
    ('Butterfly', 'Short 720p clip, 7 seconds.', Constants.butterflyUrl),
    ('Sintel', 'Trailer of the Blender short film, 52 seconds.', Constants.sintelTrailerUrl),
    ('Bee', 'Short 720p clip, 4 seconds.', Constants.beeUrl),
  ];
}
