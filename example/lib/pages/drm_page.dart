import 'dart:async';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/widgets/example_page.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class DrmPage extends StatefulWidget {
  const DrmPage({super.key});

  @override
  State<DrmPage> createState() => _DrmPageState();
}

class _DrmPageState extends State<DrmPage> {
  // Widevine works on Android only, FairPlay on iOS only.
  final bool _isAndroid = defaultTargetPlatform == TargetPlatform.android;
  late BetterPlayerController _betterPlayerController;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
    );
    _betterPlayerController = BetterPlayerController(betterPlayerConfiguration);
    unawaited(_betterPlayerController.setupDataSource(_isAndroid ? _widevineDataSource() : _fairplayDataSource()));
    super.initState();
  }

  BetterPlayerDataSource _widevineDataSource() => BetterPlayerDataSource(
    BetterPlayerDataSourceType.network,
    Constants.widevineVideoUrl,
    drmConfiguration: BetterPlayerDrmConfiguration(
      drmType: BetterPlayerDrmType.widevine,
      licenseUrl: Constants.widevineLicenseUrl,
      headers: {'Test': 'Test2'},
    ),
  );

  BetterPlayerDataSource _fairplayDataSource() => BetterPlayerDataSource(
    BetterPlayerDataSourceType.network,
    Constants.fairplayHlsUrl,
    drmConfiguration: BetterPlayerDrmConfiguration(
      drmType: BetterPlayerDrmType.fairplay,
      certificateUrl: Constants.fairplayCertificateUrl,
      licenseUrl: Constants.fairplayLicenseUrl,
    ),
  );

  @override
  Widget build(BuildContext context) => ExamplePage(
    title: 'DRM',
    description: _isAndroid
        ? 'Widevine stream, the key comes from a license URL.'
        : 'FairPlay stream (EZDRM) with a certificate URL. It needs a real device, the simulator has no FairPlay.',
    children: [PlayerFrame(child: BetterPlayer(controller: _betterPlayerController))],
  );
}
