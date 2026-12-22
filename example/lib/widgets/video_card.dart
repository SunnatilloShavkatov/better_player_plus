import 'package:better_player_example/model/video_list_data.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:material_ui/material_ui.dart';

/// List item with a [player], the texts of the [video] and the player buttons.
class VideoCard extends StatelessWidget {
  const VideoCard({
    super.key,
    required this.video,
    required this.player,
    required this.onPlay,
    required this.onPause,
    required this.onMaxVolume,
  });

  final VideoListData video;
  final Widget player;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onMaxVolume;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ExamplePage.maxContentWidth),
        child: Card(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              player,
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(video.videoTitle, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      video.videoDescription,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ExampleAction(icon: Icons.play_arrow, label: 'Play', onPressed: onPlay),
                        ExampleAction(icon: Icons.pause, label: 'Pause', onPressed: onPause),
                        ExampleAction(icon: Icons.volume_up, label: 'Max volume', onPressed: onMaxVolume),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
