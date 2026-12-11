// GestureDetector callbacks require separate statements rather than cascade chains
// ignore_for_file: cascade_invocations

import 'dart:async';

import 'package:better_player_plus/better_player_plus.dart';
import 'package:better_player_plus/src/video_player/video_player.dart';
import 'package:better_player_plus/src/video_player/video_player_platform_interface.dart';
import 'package:material_ui/material_ui.dart';

class BetterPlayerMaterialVideoProgressBar extends StatefulWidget {
  new(
    this.controller,
    this.betterPlayerController, {
    BetterPlayerProgressColors? colors,
    this.onDragEnd,
    this.onDragStart,
    this.onDragUpdate,
    this.onTapDown,
    super.key,
  }) : colors = colors ?? BetterPlayerProgressColors();

  final VideoPlayerController? controller;
  final BetterPlayerController? betterPlayerController;
  final BetterPlayerProgressColors colors;
  final void Function()? onDragStart;
  final void Function()? onDragEnd;
  final void Function(Duration position)? onDragUpdate;
  final void Function()? onTapDown;

  @override
  State<BetterPlayerMaterialVideoProgressBar> createState() => _VideoProgressBarState();
}

class _VideoProgressBarState extends State<BetterPlayerMaterialVideoProgressBar> {
  new() {
    listener = () {
      if (mounted) {
        setState(() {});
      }
    };
  }

  late VoidCallback listener;
  bool _controllerWasPlaying = false;

  VideoPlayerController? get controller => widget.controller;

  BetterPlayerController? get betterPlayerController => widget.betterPlayerController;

  Duration? lastSeek;
  Timer? _updateBlockTimer;

  @override
  void initState() {
    super.initState();
    controller!.addListener(listener);
  }

  @override
  void deactivate() {
    controller!.removeListener(listener);
    _cancelUpdateBlockTimer();
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    final bool enableProgressBarDrag =
        betterPlayerController!.betterPlayerConfiguration.controlsConfiguration.enableProgressBarDrag;

    return GestureDetector(
      onHorizontalDragStart: (DragStartDetails details) {
        if (!controller!.value.initialized || !enableProgressBarDrag) {
          return;
        }

        _controllerWasPlaying = controller!.value.isPlaying;
        if (_controllerWasPlaying) {
          unawaited(controller!.pause());
        }

        if (widget.onDragStart != null) {
          widget.onDragStart!.call();
        }
      },
      onHorizontalDragUpdate: (DragUpdateDetails details) {
        if (!controller!.value.initialized || !enableProgressBarDrag) {
          return;
        }

        _updateSeekPosition(details.globalPosition);

        if (widget.onDragUpdate != null && lastSeek != null) {
          widget.onDragUpdate!.call(lastSeek!);
        }
      },
      onHorizontalDragEnd: (DragEndDetails details) async {
        if (!enableProgressBarDrag) {
          return;
        }

        if (lastSeek != null) {
          await betterPlayerController?.seekTo(lastSeek!);
        }

        if (_controllerWasPlaying) {
          unawaited(betterPlayerController?.play());
        }
        _setupUpdateBlockTimer();

        if (widget.onDragEnd != null) {
          widget.onDragEnd!.call();
        }
      },
      onTapDown: (TapDownDetails details) {
        if (!controller!.value.initialized || !enableProgressBarDrag) {
          return;
        }
        unawaited(seekToRelativePosition(details.globalPosition));
        _setupUpdateBlockTimer();
        if (widget.onTapDown != null) {
          widget.onTapDown!.call();
        }
      },
      child: Center(
        child: Container(
          height: MediaQuery.of(context).size.height / 2,
          width: MediaQuery.of(context).size.width,
          color: Colors.transparent,
          child: CustomPaint(painter: _ProgressBarPainter(_getValue(), widget.colors)),
        ),
      ),
    );
  }

  void _setupUpdateBlockTimer() {
    _updateBlockTimer = Timer(const Duration(milliseconds: 1000), () {
      lastSeek = null;
      _cancelUpdateBlockTimer();
    });
  }

  void _cancelUpdateBlockTimer() {
    _updateBlockTimer?.cancel();
    _updateBlockTimer = null;
  }

  VideoPlayerValue _getValue() {
    if (lastSeek != null) {
      return controller!.value.copyWith(position: lastSeek);
    } else {
      return controller!.value;
    }
  }

  /// Position in the video under [globalPosition], or `null` when it cannot be computed yet.
  Duration? _positionAt(Offset globalPosition) {
    final RenderObject? renderObject = context.findRenderObject();
    final Duration? duration = controller!.value.duration;
    if (renderObject is! RenderBox ||
        duration == null ||
        duration.inMilliseconds <= 0 ||
        renderObject.size.width <= 0) {
      return null;
    }
    final Offset tapPos = renderObject.globalToLocal(globalPosition);
    final double relative = (tapPos.dx / renderObject.size.width).clamp(0.0, 1.0);
    return duration * relative;
  }

  void _updateSeekPosition(Offset globalPosition) {
    final Duration? position = _positionAt(globalPosition);
    if (position != null) {
      setState(() => lastSeek = position);
    }
  }

  Future<void> seekToRelativePosition(Offset globalPosition) async {
    final Duration? position = _positionAt(globalPosition);
    if (position != null) {
      lastSeek = position;
      await betterPlayerController!.seekTo(position);
    }
  }
}

class _ProgressBarPainter extends CustomPainter {
  new(this.value, this.colors);

  VideoPlayerValue value;
  BetterPlayerProgressColors colors;

  @override
  bool shouldRepaint(CustomPainter painter) => true;

  @override
  void paint(Canvas canvas, Size size) {
    const height = 2.0;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromPoints(Offset(0, size.height / 2), Offset(size.width, size.height / 2 + height)),
        const Radius.circular(4),
      ),
      colors.backgroundPaint,
    );
    final duration = value.duration;
    if (!value.initialized ||
        duration == null ||
        duration.inMilliseconds <= 0 ||
        !size.width.isFinite ||
        size.width <= 0) {
      return;
    }
    final double playedPartPercent = _safeFraction(value.position, duration);
    final double playedPart = (playedPartPercent * size.width).clamp(0.0, size.width);
    for (final DurationRange range in value.buffered) {
      final double startFraction = _safeFractionValue(range.startFraction(duration));
      final double endFraction = _safeFractionValue(range.endFraction(duration));
      if (endFraction <= startFraction) {
        continue;
      }
      final double start = (startFraction * size.width).clamp(0.0, size.width);
      final double end = (endFraction * size.width).clamp(0.0, size.width);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromPoints(Offset(start, size.height / 2), Offset(end, size.height / 2 + height)),
          const Radius.circular(4),
        ),
        colors.bufferedPaint,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromPoints(Offset(0, size.height / 2), Offset(playedPart, size.height / 2 + height)),
        const Radius.circular(4),
      ),
      colors.playedPaint,
    );
    canvas.drawCircle(Offset(playedPart, size.height / 2 + height / 2), height * 3, colors.handlePaint);
  }

  double _safeFraction(Duration part, Duration total) {
    final totalMs = total.inMilliseconds;
    if (totalMs <= 0) {
      return 0;
    }
    return _safeFractionValue(part.inMilliseconds / totalMs);
  }

  double _safeFractionValue(double fraction) {
    if (!fraction.isFinite || fraction.isNaN) {
      return 0;
    }
    return fraction.clamp(0.0, 1.0);
  }
}
