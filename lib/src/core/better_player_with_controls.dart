import 'dart:async';
import 'dart:math';

import 'package:better_player_plus/better_player_plus.dart';
import 'package:better_player_plus/src/configuration/better_player_controller_event.dart';
import 'package:better_player_plus/src/controls/better_player_cupertino_controls.dart';
import 'package:better_player_plus/src/controls/better_player_material_controls.dart';
import 'package:better_player_plus/src/core/better_player_utils.dart';
import 'package:better_player_plus/src/io/platform_io.dart';
import 'package:better_player_plus/src/subtitles/better_player_subtitles_drawer.dart';
import 'package:better_player_plus/src/video_player/video_player.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class BetterPlayerWithControls extends StatefulWidget {
  const new({super.key, this.controller});

  final BetterPlayerController? controller;

  @override
  State<BetterPlayerWithControls> createState() => _BetterPlayerWithControlsState();
}

class _BetterPlayerWithControlsState extends State<BetterPlayerWithControls> {
  BetterPlayerSubtitlesConfiguration get subtitlesConfiguration =>
      widget.controller!.betterPlayerConfiguration.subtitlesConfiguration;

  BetterPlayerControlsConfiguration get controlsConfiguration => widget.controller!.betterPlayerControlsConfiguration;

  final StreamController<bool> playerVisibilityStreamController = StreamController();

  bool _initialized = false;

  StreamSubscription<BetterPlayerControllerEvent>? _controllerEventSubscription;

  @override
  void initState() {
    playerVisibilityStreamController.add(true);
    _controllerEventSubscription = widget.controller?.controllerEventStream.listen(_onControllerChanged);
    super.initState();
  }

  @override
  void didUpdateWidget(BetterPlayerWithControls oldWidget) {
    if (oldWidget.controller != widget.controller) {
      unawaited(_controllerEventSubscription?.cancel());
      _controllerEventSubscription = widget.controller?.controllerEventStream.listen(_onControllerChanged);
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    unawaited(playerVisibilityStreamController.close());
    unawaited(_controllerEventSubscription?.cancel());
    super.dispose();
  }

  void _onControllerChanged(BetterPlayerControllerEvent event) {
    setState(() {
      if (!_initialized) {
        _initialized = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final BetterPlayerController betterPlayerController = BetterPlayerController.of(context);

    double? aspectRatio;
    if (betterPlayerController.isFullScreen) {
      if (betterPlayerController.betterPlayerConfiguration.autoDetectFullscreenDeviceOrientation ||
          betterPlayerController.betterPlayerConfiguration.autoDetectFullscreenAspectRatio) {
        aspectRatio = betterPlayerController.videoPlayerController?.value.aspectRatio ?? 1.0;
      } else {
        aspectRatio =
            betterPlayerController.betterPlayerConfiguration.fullScreenAspectRatio ??
            BetterPlayerUtils.calculateAspectRatio(context);
      }
    } else {
      aspectRatio = betterPlayerController.getAspectRatio();
    }

    aspectRatio ??= 16 / 9;
    if (aspectRatio.isNaN || aspectRatio.isInfinite || aspectRatio <= 0) {
      aspectRatio = 16 / 9;
    }
    final innerContainer = Container(
      width: double.infinity,
      color: betterPlayerController.betterPlayerConfiguration.controlsConfiguration.backgroundColor,
      child: AspectRatio(aspectRatio: aspectRatio, child: _buildPlayerWithControls(betterPlayerController, context)),
    );

    if (betterPlayerController.betterPlayerConfiguration.expandToFill) {
      return Center(child: innerContainer);
    } else {
      return innerContainer;
    }
  }

  Container _buildPlayerWithControls(BetterPlayerController betterPlayerController, BuildContext context) {
    final configuration = betterPlayerController.betterPlayerConfiguration;
    var rotation = configuration.rotation;

    if (!(rotation <= 360 && rotation % 90 == 0)) {
      BetterPlayerUtils.log('Invalid rotation provided. Using rotation = 0');
      rotation = 0;
    }
    if (betterPlayerController.betterPlayerDataSource == null) {
      return Container();
    }
    _initialized = true;

    final bool placeholderOnTop = betterPlayerController.betterPlayerConfiguration.placeholderOnTop;
    // Container needed to provide constraints to the Stack inside
    // ignore: avoid_unnecessary_containers
    return Container(
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          if (placeholderOnTop) _buildPlaceholder(betterPlayerController),
          Transform.rotate(
            angle: rotation * pi / 180,
            child: _BetterPlayerVideoFitWidget(betterPlayerController, betterPlayerController.getFit()),
          ),
          betterPlayerController.betterPlayerConfiguration.overlay ?? Container(),
          BetterPlayerSubtitlesDrawer(
            betterPlayerController: betterPlayerController,
            betterPlayerSubtitlesConfiguration: subtitlesConfiguration,
            subtitles: betterPlayerController.subtitlesLines,
            playerVisibilityStream: playerVisibilityStreamController.stream,
          ),
          if (!placeholderOnTop) _buildPlaceholder(betterPlayerController),
          _buildControls(context, betterPlayerController),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(BetterPlayerController betterPlayerController) =>
      betterPlayerController.betterPlayerDataSource?.placeholder ??
      betterPlayerController.betterPlayerConfiguration.placeholder ??
      Container();

  Widget _buildControls(BuildContext context, BetterPlayerController betterPlayerController) {
    if (controlsConfiguration.showControls) {
      BetterPlayerTheme? playerTheme = controlsConfiguration.playerTheme;
      if (playerTheme == null) {
        if (isAndroid || kIsWeb) {
          playerTheme = BetterPlayerTheme.material;
        } else {
          playerTheme = BetterPlayerTheme.cupertino;
        }
      }

      if (controlsConfiguration.customControlsBuilder != null && playerTheme == BetterPlayerTheme.custom) {
        return controlsConfiguration.customControlsBuilder!(
          betterPlayerController,
          onControlsVisibilityChanged,
          controlsConfiguration,
        );
      } else if (playerTheme == BetterPlayerTheme.material) {
        return _buildMaterialControl();
      } else if (playerTheme == BetterPlayerTheme.cupertino) {
        return _buildCupertinoControl();
      }
    }

    return const SizedBox();
  }

  Widget _buildMaterialControl() => BetterPlayerMaterialControls(
    onControlsVisibilityChanged: onControlsVisibilityChanged,
    controlsConfiguration: controlsConfiguration,
  );

  Widget _buildCupertinoControl() => BetterPlayerCupertinoControls(
    onControlsVisibilityChanged: onControlsVisibilityChanged,
    controlsConfiguration: controlsConfiguration,
  );

  // Passed as the public customControlsBuilder visibility callback, so the type is fixed.
  void onControlsVisibilityChanged({required bool visibility}) {
    playerVisibilityStreamController.add(visibility);
  }
}

///Widget used to set the proper box fit of the video. Default fit is 'fill'.
class _BetterPlayerVideoFitWidget extends StatefulWidget {
  const new(this.betterPlayerController, this.boxFit);

  final BetterPlayerController betterPlayerController;
  final BoxFit boxFit;

  @override
  _BetterPlayerVideoFitWidgetState createState() => _BetterPlayerVideoFitWidgetState();
}

class _BetterPlayerVideoFitWidgetState extends State<_BetterPlayerVideoFitWidget> {
  VideoPlayerController? get controller => widget.betterPlayerController.videoPlayerController;

  bool _initialized = false;

  VoidCallback? _initializedListener;

  bool _started = false;

  String? _lastAppliedGravity;
  String? _pendingGravity;

  StreamSubscription<BetterPlayerControllerEvent>? _controllerEventSubscription;

  @override
  void initState() {
    super.initState();
    if (!widget.betterPlayerController.betterPlayerConfiguration.showPlaceholderUntilPlay) {
      _started = true;
    } else {
      _started = widget.betterPlayerController.hasCurrentDataSourceStarted;
    }

    _initialize();
  }

  @override
  void didUpdateWidget(_BetterPlayerVideoFitWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.betterPlayerController.videoPlayerController != controller) {
      if (_initializedListener != null) {
        oldWidget.betterPlayerController.videoPlayerController?.removeListener(_initializedListener!);
      }
      _initialized = false;
      _initialize();
    }
  }

  void _initialize() {
    if (controller?.value.initialized == false) {
      _initializedListener = () {
        if (!mounted) {
          return;
        }

        if (_initialized != controller?.value.initialized) {
          _initialized = controller?.value.initialized ?? false;
          setState(() {});
        }
      };
      controller?.addListener(_initializedListener!);
    } else {
      _initialized = true;
    }

    _controllerEventSubscription = widget.betterPlayerController.controllerEventStream.listen((event) {
      if (event == BetterPlayerControllerEvent.play) {
        if (!_started) {
          setState(() {
            _started = widget.betterPlayerController.hasCurrentDataSourceStarted;
          });
        }
      }

      if (event == BetterPlayerControllerEvent.setupDataSource) {
        setState(() {
          // A paused source change only hides the video when waiting for play is requested.
          _started = !widget.betterPlayerController.betterPlayerConfiguration.showPlaceholderUntilPlay;
        });
      }

      if (event == BetterPlayerControllerEvent.setFit) {
        if (isIOS) {
          _applyBoxFitOnIOS(widget.betterPlayerController.getFit());
        }
      }
    });
  }

  /// Converts [BoxFit] to a native iOS AVLayerVideoGravity string and applies it.
  String _gravityForBoxFit(BoxFit boxFit) {
    switch (boxFit) {
      case BoxFit.fill:
        return 'stretch';
      case BoxFit.cover:
        return 'fill';
      case BoxFit.contain:
      case BoxFit.fitWidth:
      case BoxFit.fitHeight:
      case BoxFit.scaleDown:
      case BoxFit.none:
        return 'aspect';
    }
  }

  void _applyBoxFitOnIOS(BoxFit boxFit) {
    final String gravity = _gravityForBoxFit(boxFit);
    if (_lastAppliedGravity != gravity) {
      _lastAppliedGravity = gravity;
      unawaited(controller?.setAspectRatio(gravity));
    }
  }

  void _scheduleBoxFitApplyOnIOS(BoxFit boxFit) {
    final String gravity = _gravityForBoxFit(boxFit);
    if (_lastAppliedGravity == gravity || _pendingGravity == gravity) {
      return;
    }
    _pendingGravity = gravity;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !isIOS) {
        _pendingGravity = null;
        return;
      }
      _pendingGravity = null;
      _applyBoxFitOnIOS(widget.boxFit);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_initialized && _started) {
      // iOS platform views (UiKitView) don't play well with Clip/Transform/FittedBox.
      // Apply BoxFit as native video gravity on iOS instead.
      if (isIOS) {
        _scheduleBoxFitApplyOnIOS(widget.boxFit);
        return SizedBox.expand(child: VideoPlayer(controller));
      }
      return Center(
        child: ClipRect(
          child: SizedBox.expand(
            child: FittedBox(
              fit: widget.boxFit,
              child: SizedBox(
                width: max(1, controller?.value.size?.width ?? 1.0),
                height: max(1, controller?.value.size?.height ?? 1.0),
                child: VideoPlayer(controller),
              ),
            ),
          ),
        ),
      );
    } else {
      return const SizedBox();
    }
  }

  @override
  void dispose() {
    if (_initializedListener != null) {
      widget.betterPlayerController.videoPlayerController?.removeListener(_initializedListener!);
    }
    unawaited(_controllerEventSubscription?.cancel());
    super.dispose();
  }
}
