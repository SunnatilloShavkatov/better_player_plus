import 'package:better_player_plus/src/video_player/video_player.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final TestDefaultBinaryMessenger messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const MethodChannel channel = MethodChannel('better_player_channel');
  const String eventsChannelName = 'better_player_channel/videoEvents0';

  late int position;
  late int absolutePosition;
  late Duration positionDelay;
  late Map<String, int> calls;

  Future<VideoPlayerController> startPlaying(WidgetTester tester) async {
    position = 0;
    calls = <String, int>{};
    messenger
      ..setMockMethodCallHandler(channel, (MethodCall methodCall) async {
        calls.update(methodCall.method, (int count) => count + 1, ifAbsent: () => 1);
        switch (methodCall.method) {
          case 'create':
            return <String, dynamic>{'textureId': 0};
          case 'position':
            final int answer = position;
            if (positionDelay > Duration.zero) {
              await Future<void>.delayed(positionDelay);
            }
            return answer;
          case 'absolutePosition':
            return absolutePosition;
        }
        return null;
      })
      ..setMockMethodCallHandler(const MethodChannel(eventsChannelName), (MethodCall methodCall) async => null);

    final VideoPlayerController controller = VideoPlayerController();
    await tester.pump();
    await controller.play();
    return controller;
  }

  setUp(() {
    absolutePosition = 0;
    positionDelay = Duration.zero;
  });

  tearDown(() {
    messenger
      ..setMockMethodCallHandler(channel, null)
      ..setMockMethodCallHandler(const MethodChannel(eventsChannelName), null);
  });

  Future<void> pumpTicks(WidgetTester tester, int count, {int step = 0}) async {
    for (int i = 0; i < count; i++) {
      position += step;
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('notifies once per tick and rarely asks for a missing absolute position', (WidgetTester tester) async {
    final VideoPlayerController controller = await startPlaying(tester);
    int notifications = 0;
    controller.addListener(() => notifications++);

    await pumpTicks(tester, 10, step: 300);

    expect(controller.value.position, const Duration(seconds: 3));
    expect(notifications, 10);
    expect(calls['position'], 10);
    expect(calls['absolutePosition'], 1);
    await controller.pause();
  });

  testWidgets('does not notify while the position stands still', (WidgetTester tester) async {
    final VideoPlayerController controller = await startPlaying(tester);
    int notifications = 0;
    controller.addListener(() => notifications++);

    await pumpTicks(tester, 5);

    expect(notifications, 0);
    await controller.pause();
  });

  testWidgets('keeps updating the absolute position of a stream that has one', (WidgetTester tester) async {
    absolutePosition = 1700000000000;
    final VideoPlayerController controller = await startPlaying(tester);

    await pumpTicks(tester, 5, step: 300);

    expect(controller.value.absolutePosition, isNotNull);
    expect(calls['absolutePosition'], 5);
    await controller.pause();
  });

  testWidgets('does not pile up requests and drops an answer that arrives after pause', (WidgetTester tester) async {
    positionDelay = const Duration(seconds: 1);
    final VideoPlayerController controller = await startPlaying(tester);

    await pumpTicks(tester, 3, step: 300);
    expect(calls['position'], 1);

    await controller.pause();
    await tester.pump(const Duration(seconds: 2));
    expect(controller.value.position, Duration.zero);
  });
}
