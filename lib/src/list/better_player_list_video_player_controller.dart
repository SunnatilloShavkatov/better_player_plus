import 'dart:async';

import 'package:better_player_plus/better_player_plus.dart';

///Controller of Better Player List Video Player.
class BetterPlayerListVideoPlayerController {
  BetterPlayerController? innerBetterPlayerController;

  void setVolume(double volume) {
    unawaited(innerBetterPlayerController?.setVolume(volume));
  }

  void pause() {
    unawaited(innerBetterPlayerController?.pause());
  }

  void play() {
    unawaited(innerBetterPlayerController?.play());
  }

  void seekTo(Duration duration) {
    unawaited(innerBetterPlayerController?.seekTo(duration));
  }

  // Kept as a method (not a setter) to maintain a consistent API with the rest of the controller
  // ignore: use_setters_to_change_properties
  void setBetterPlayerController(BetterPlayerController? betterPlayerController) {
    innerBetterPlayerController = betterPlayerController;
  }

  // Public API kept positional to avoid a breaking change for package users.
  // ignore: avoid_positional_boolean_parameters
  void setMixWithOthers(bool mixWithOthers) {
    innerBetterPlayerController?.setMixWithOthers(mixWithOthers);
  }
}
