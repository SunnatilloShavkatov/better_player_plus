import 'dart:async';

import 'package:better_player_example/model/video_list_data.dart';
import 'package:better_player_example/pages/reusable_video_list/reusable_video_list_controller.dart';
import 'package:better_player_example/widgets/video_card.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class ReusableVideoListWidget extends StatefulWidget {
  const ReusableVideoListWidget({super.key, this.videoListData, this.videoListController, this.canBuildVideo});

  final VideoListData? videoListData;
  final ReusableVideoListController? videoListController;
  final bool Function()? canBuildVideo;

  @override
  State<ReusableVideoListWidget> createState() => _ReusableVideoListWidgetState();
}

class _ReusableVideoListWidgetState extends State<ReusableVideoListWidget> {
  VideoListData? get videoListData => widget.videoListData;
  BetterPlayerController? controller;
  StreamController<BetterPlayerController?> betterPlayerControllerStreamController = StreamController.broadcast();
  bool _initialized = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(betterPlayerControllerStreamController.close());
    super.dispose();
  }

  void _setupController() {
    if (controller == null) {
      controller = widget.videoListController!.getBetterPlayerController();
      if (controller != null) {
        unawaited(
          controller!.setupDataSource(
            BetterPlayerDataSource.network(
              videoListData!.videoUrl,
              cacheConfiguration: const BetterPlayerCacheConfiguration(useCache: true),
            ),
          ),
        );
        if (!betterPlayerControllerStreamController.isClosed) {
          betterPlayerControllerStreamController.add(controller);
        }
        controller!.addEventsListener(onPlayerEvent);
      }
    }
  }

  void _freeController() {
    if (!_initialized) {
      _initialized = true;
      return;
    }
    if (controller != null && _initialized) {
      controller!.removeEventsListener(onPlayerEvent);
      widget.videoListController!.freeBetterPlayerController(controller);
      unawaited(controller!.pause());
      controller = null;
      if (!betterPlayerControllerStreamController.isClosed) {
        betterPlayerControllerStreamController.add(null);
      }
      _initialized = false;
    }
  }

  void onPlayerEvent(BetterPlayerEvent event) {
    if (event.betterPlayerEventType == BetterPlayerEventType.progress) {
      videoListData!.lastPosition = event.parameters!['progress'] as Duration?;
    }
    if (event.betterPlayerEventType == BetterPlayerEventType.initialized) {
      if (videoListData!.lastPosition != null) {
        unawaited(controller!.seekTo(videoListData!.lastPosition!));
      }
      if (videoListData!.wasPlaying!) {
        unawaited(controller!.play());
      }
    }
  }

  ///when fast scrolling through the list
  @override
  Widget build(BuildContext context) => VideoCard(
    video: videoListData!,
    onPlay: () => unawaited(controller?.play()),
    onPause: () => unawaited(controller?.pause()),
    onMaxVolume: () => unawaited(controller?.setVolume(1)),
    player: VisibilityDetector(
      key: Key(hashCode.toString() + DateTime.now().toString()),
      onVisibilityChanged: (info) {
        if (!widget.canBuildVideo!()) {
          _timer?.cancel();
          _timer = null;
          _timer = Timer(const Duration(milliseconds: 500), () {
            if (info.visibleFraction >= 0.6) {
              _setupController();
            } else {
              _freeController();
            }
          });
          return;
        }
        if (info.visibleFraction >= 0.6) {
          _setupController();
        } else {
          _freeController();
        }
      },
      child: StreamBuilder<BetterPlayerController?>(
        stream: betterPlayerControllerStreamController.stream,
        builder: (context, snapshot) => AspectRatio(
          aspectRatio: 16 / 9,
          child: controller != null
              ? BetterPlayer(controller: controller!)
              : const ColoredBox(
                  color: Colors.black,
                  child: Center(
                    child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                  ),
                ),
        ),
      ),
    ),
  );

  @override
  void deactivate() {
    if (controller != null) {
      videoListData!.wasPlaying = controller!.isPlaying();
    }
    _initialized = true;
    super.deactivate();
  }
}
