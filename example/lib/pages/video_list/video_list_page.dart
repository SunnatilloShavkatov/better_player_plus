import 'package:better_player_example/model/video_list_data.dart';
import 'package:better_player_example/pages/video_list/video_list_widget.dart';
import 'package:material_ui/material_ui.dart';

class VideoListPage extends StatefulWidget {
  const VideoListPage({super.key});

  @override
  State<VideoListPage> createState() => _VideoListPageState();
}

class _VideoListPageState extends State<VideoListPage> {
  final List<VideoListData> dataList = VideoListData.samples(10);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Video in list'),
      actions: [
        IconButton(
          tooltip: 'Update page state',
          icon: const Icon(Icons.refresh),
          // Rebuilds the page to show that the players keep playing.
          onPressed: () => setState(() {}),
        ),
      ],
    ),
    body: ListView.builder(
      itemCount: dataList.length,
      itemBuilder: (context, index) => VideoListWidget(videoListData: dataList[index]),
    ),
  );
}
