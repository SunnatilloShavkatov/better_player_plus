import 'dart:async';
import 'dart:ui_web' as ui_web;

import 'package:better_player_plus/src/configuration/better_player_buffering_configuration.dart';
import 'package:better_player_plus/src/video_player/video_player_platform_interface.dart';
import 'package:better_player_plus/src/web/web_video_player.dart';
import 'package:better_player_plus/src/web/web_video_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Plays videos with the HTML `<video>` element, and with hls.js when the app loaded it.
///
/// The browser owns caching and media notifications, so those calls do nothing here.
class WebVideoPlayerPlatform extends VideoPlayerPlatform {
  final Map<int, WebVideoPlayer> _players = <int, WebVideoPlayer>{};
  int _nextId = 0;

  WebVideoPlayer _player(int? textureId) {
    final WebVideoPlayer? player = _players[textureId];
    if (player == null) {
      throw PlatformException(code: 'no_player', message: 'No player with id $textureId');
    }
    return player;
  }

  @override
  Future<void> init() async {
    for (final WebVideoPlayer player in _players.values) {
      player.dispose();
    }
    _players.clear();
  }

  @override
  Future<int?> create({BetterPlayerBufferingConfiguration? bufferingConfiguration}) async {
    final int id = _nextId++;
    _players[id] = WebVideoPlayer(bufferingConfiguration: bufferingConfiguration);
    return id;
  }

  @override
  Future<void> dispose(int? textureId) async => _players.remove(textureId)?.dispose();

  @override
  Future<void> setDataSource(int? textureId, DataSource dataSource) async {
    final WebVideoPlayer player = _player(textureId);
    final List<String?> drm = <String?>[dataSource.licenseUrl, dataSource.certificateUrl, dataSource.clearKey];
    if (drm.any((String? value) => value != null && value.isNotEmpty)) {
      player.clear();
      throw PlatformException(code: 'unsupported_drm', message: 'Widevine, FairPlay and ClearKey do not work on web');
    }
    final String url;
    if (dataSource.sourceType == DataSourceType.asset) {
      final String? package = dataSource.package;
      final String asset = dataSource.asset!;
      url = ui_web.assetManager.getAssetUrl(package == null || package.isEmpty ? asset : 'packages/$package/$asset');
    } else {
      url = dataSource.uri!;
    }
    player.setSource(url, dataSource);
  }

  @override
  Stream<VideoEvent> videoEventsFor(int? textureId) => _player(textureId).events;

  @override
  Future<void> setLooping(int? textureId, {required bool looping}) async =>
      _player(textureId).setLooping(looping: looping);

  @override
  Future<void> play(int? textureId) async => _player(textureId).play();

  @override
  Future<void> pause(int? textureId) async => _player(textureId).pause();

  @override
  Future<void> setVolume(int? textureId, double volume) async => _player(textureId).setVolume(volume);

  @override
  Future<void> setSpeed(int? textureId, double speed) async {
    if (speed < 0 || speed > 2) {
      throw PlatformException(code: 'unsupported_speed', message: 'Speed must be >= 0.0 and <= 2.0');
    }
    _player(textureId).setSpeed(speed);
  }

  @override
  Future<void> setAspectRatio(int? textureId, String aspectRatio) async {}

  @override
  Future<void> setTrackParameters(int? textureId, int? width, int? height, int? bitrate) async =>
      _player(textureId).setTrackParameters(width, height, bitrate);

  @override
  Future<void> seekTo(int? textureId, Duration? position) async => _player(textureId).seekTo(position!);

  @override
  Future<Duration> getPosition(int? textureId) async => _players[textureId]?.position ?? Duration.zero;

  @override
  Future<DateTime?> getAbsolutePosition(int? textureId) async => _players[textureId]?.absolutePosition;

  @override
  Future<void> setAudioTrack(int? textureId, String? name, int? index) async =>
      _player(textureId).setAudioTrack(name, index);

  @override
  Future<bool?> isPictureInPictureEnabled(int? textureId) async => web.document.pictureInPictureEnabled;

  @override
  Future<void> enablePictureInPicture(int? textureId, double? top, double? left, double? width, double? height) =>
      _player(textureId).enterPictureInPicture();

  @override
  Future<void> disablePictureInPicture(int? textureId) => _player(textureId).exitPictureInPicture();

  @override
  Future<void> setAutomaticPictureInPicture(int? textureId, {required bool enabled}) async {}

  @override
  Future<void> setMixWithOthers(int? textureId, {required bool mixWithOthers}) async {}

  @override
  Future<void> preCache(DataSource dataSource, int preCacheSize) async {}

  @override
  Future<void> stopPreCache(String url, String? cacheKey) async {}

  @override
  Future<void> clearCache() async {}

  @override
  Widget buildView(int? textureId) {
    final WebVideoPlayer? player = _players[textureId];
    return player == null ? const SizedBox() : WebVideoView(player, key: ObjectKey(player));
  }
}
