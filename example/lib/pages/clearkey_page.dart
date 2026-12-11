import 'dart:async';

import 'dart:io';

import 'package:better_player_example/constants.dart';
import 'package:better_player_example/utils.dart';
import 'package:better_player_plus/better_player_plus.dart';
import 'package:material_ui/material_ui.dart';

class ClearKeyPage extends StatefulWidget {
  const ClearKeyPage({super.key});

  @override
  State<StatefulWidget> createState() => _ClearKeyState();
}

class _ClearKeyState extends State<ClearKeyPage> {
  late BetterPlayerController _clearKeyControllerFile;
  late BetterPlayerController _clearKeyControllerBroken;
  late BetterPlayerController _clearKeyControllerNetwork;
  late BetterPlayerController _clearKeyControllerMemory;

  @override
  void initState() {
    const BetterPlayerConfiguration betterPlayerConfiguration = BetterPlayerConfiguration(
      aspectRatio: 16 / 9,
      fit: BoxFit.contain,
    );
    _clearKeyControllerFile = BetterPlayerController(betterPlayerConfiguration);
    _clearKeyControllerBroken = BetterPlayerController(betterPlayerConfiguration);
    _clearKeyControllerNetwork = BetterPlayerController(betterPlayerConfiguration);
    _clearKeyControllerMemory = BetterPlayerController(betterPlayerConfiguration);

    unawaited(_setupDataSources());

    super.initState();
  }

  Future<void> _setupDataSources() async {
    final clearKeyDataSourceFile = BetterPlayerDataSource(
      BetterPlayerDataSourceType.file,
      await Utils.getFileUrl(Constants.fileTestVideoEncryptUrl),
      drmConfiguration: BetterPlayerDrmConfiguration(
        drmType: BetterPlayerDrmType.clearKey,
        clearKey: BetterPlayerClearKeyUtils.generateKey({
          'f3c5e0361e6654b28f8049c778b23946': 'a4631a153a443df9eed0593043db7519',
          'abba271e8bcf552bbd2e86a434a9a5d9': '69eaa802a6763af979e8d1940fb88392',
        }),
      ),
    );

    await _clearKeyControllerFile.setupDataSource(clearKeyDataSourceFile);

    final BetterPlayerDataSource clearKeyDataSourceBroken = BetterPlayerDataSource(
      BetterPlayerDataSourceType.file,
      await Utils.getFileUrl(Constants.fileTestVideoEncryptUrl),
      drmConfiguration: BetterPlayerDrmConfiguration(
        drmType: BetterPlayerDrmType.clearKey,
        clearKey: BetterPlayerClearKeyUtils.generateKey({
          'f3c5e0361e6654b28f8049c778b23946': 'a4631a153a443df9eed0593043d11111',
          'abba271e8bcf552bbd2e86a434a9a5d9': '69eaa802a6763af979e8d1940fb11111',
        }),
      ),
    );

    await _clearKeyControllerBroken.setupDataSource(clearKeyDataSourceBroken);

    final clearKeyDataSourceNetwork = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      Constants.networkTestVideoEncryptUrl,
      drmConfiguration: BetterPlayerDrmConfiguration(
        drmType: BetterPlayerDrmType.clearKey,
        clearKey: BetterPlayerClearKeyUtils.generateKey({
          'f3c5e0361e6654b28f8049c778b23946': 'a4631a153a443df9eed0593043db7519',
          'abba271e8bcf552bbd2e86a434a9a5d9': '69eaa802a6763af979e8d1940fb88392',
        }),
      ),
    );

    await _clearKeyControllerNetwork.setupDataSource(clearKeyDataSourceNetwork);

    final clearKeyDataSourceMemory = BetterPlayerDataSource(
      BetterPlayerDataSourceType.memory,
      '',
      bytes: File(await Utils.getFileUrl(Constants.fileTestVideoEncryptUrl)).readAsBytesSync(),
      drmConfiguration: BetterPlayerDrmConfiguration(
        drmType: BetterPlayerDrmType.clearKey,
        clearKey: BetterPlayerClearKeyUtils.generateKey({
          'f3c5e0361e6654b28f8049c778b23946': 'a4631a153a443df9eed0593043db7519',
          'abba271e8bcf552bbd2e86a434a9a5d9': '69eaa802a6763af979e8d1940fb88392',
        }),
      ),
    );

    await _clearKeyControllerMemory.setupDataSource(clearKeyDataSourceMemory);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ClearKey DRM')),
    body: SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('ClearKey Protection  with valid key.', style: TextStyle(fontSize: 16)),
          ),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: BetterPlayer(controller: _clearKeyControllerFile),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('ClearKey Protection with invalid key.', style: TextStyle(fontSize: 16)),
          ),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: BetterPlayer(controller: _clearKeyControllerBroken),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('ClearKey Protection Network with valid key.', style: TextStyle(fontSize: 16)),
          ),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: BetterPlayer(controller: _clearKeyControllerNetwork),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('ClearKey Protection Asset with valid key.', style: TextStyle(fontSize: 16)),
          ),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: BetterPlayer(controller: _clearKeyControllerMemory),
          ),
          const SizedBox(height: 100),
        ],
      ),
    ),
  );
}
