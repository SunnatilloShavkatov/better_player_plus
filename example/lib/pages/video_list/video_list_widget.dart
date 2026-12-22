import 'package:better_player_example/model/video_list_data.dart';
import 'package:better_player_example/widgets/video_card.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class VideoListWidget extends StatefulWidget {
  const VideoListWidget({super.key, required this.videoListData});
  final VideoListData videoListData;

  @override
  State<VideoListWidget> createState() => _VideoListWidgetState();
}

class _VideoListWidgetState extends State<VideoListWidget> {
  final BetterPlayerListVideoPlayerController controller = BetterPlayerListVideoPlayerController();

  @override
  Widget build(BuildContext context) => VideoCard(
    video: widget.videoListData,
    onPlay: controller.play,
    onPause: controller.pause,
    onMaxVolume: () => controller.setVolume(1),
    player: AspectRatio(
      aspectRatio: 16 / 9,
      child: BetterPlayerListVideoPlayer(
        BetterPlayerDataSource(
          BetterPlayerDataSourceType.network,
          widget.videoListData.videoUrl,
          notificationConfiguration: BetterPlayerNotificationConfiguration(
            showNotification: false,
            title: widget.videoListData.videoTitle,
            author: 'Test',
          ),
          bufferingConfiguration: const BetterPlayerBufferingConfiguration(
            minBufferMs: 2000,
            maxBufferMs: 10000,
            bufferForPlaybackMs: 1000,
            bufferForPlaybackAfterRebufferMs: 2000,
          ),
        ),
        configuration: const BetterPlayerConfiguration(aspectRatio: 16 / 9, fit: BoxFit.contain),
        playFraction: 0.8,
        betterPlayerListVideoPlayerController: controller,
      ),
    ),
  );
}
