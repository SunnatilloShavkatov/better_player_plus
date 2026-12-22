import 'package:better_player_example/model/video_list_data.dart';
import 'package:better_player_example/pages/reusable_video_list/reusable_video_list_controller.dart';
import 'package:better_player_example/pages/reusable_video_list/reusable_video_list_widget.dart';
import 'package:material_ui/material_ui.dart';

class ReusableVideoListPage extends StatefulWidget {
  const ReusableVideoListPage({super.key});

  @override
  State<ReusableVideoListPage> createState() => _ReusableVideoListPageState();
}

class _ReusableVideoListPageState extends State<ReusableVideoListPage> {
  ReusableVideoListController videoListController = ReusableVideoListController();
  final List<VideoListData> dataList = VideoListData.samples(10);
  final ScrollController _scrollController = ScrollController();
  int lastMilli = DateTime.now().millisecondsSinceEpoch;
  bool _canBuildVideo = true;

  @override
  void dispose() {
    videoListController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reusable video list')),
    body: NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final now = DateTime.now();
        final timeDiff = now.millisecondsSinceEpoch - lastMilli;
        if (notification is ScrollUpdateNotification) {
          final pixelsPerMilli = notification.scrollDelta! / timeDiff;
          if (pixelsPerMilli.abs() > 1) {
            _canBuildVideo = false;
          } else {
            _canBuildVideo = true;
          }
          lastMilli = DateTime.now().millisecondsSinceEpoch;
        }

        if (notification is ScrollEndNotification) {
          _canBuildVideo = true;
          lastMilli = DateTime.now().millisecondsSinceEpoch;
        }

        return true;
      },
      child: ListView.builder(
        itemCount: dataList.length,
        controller: _scrollController,
        itemBuilder: (context, index) {
          final VideoListData videoListData = dataList[index];
          return ReusableVideoListWidget(
            videoListData: videoListData,
            videoListController: videoListController,
            canBuildVideo: _checkCanBuildVideo,
          );
        },
      ),
    ),
  );

  bool _checkCanBuildVideo() => _canBuildVideo;
}
