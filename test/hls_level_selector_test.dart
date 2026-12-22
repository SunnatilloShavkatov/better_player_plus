import 'package:better_player_plus/src/web/hls_level_selector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const List<HlsLevelInfo> levels = <HlsLevelInfo>[
    (width: 640, height: 360, bitrate: 800000),
    (width: 1280, height: 720, bitrate: 2000000),
    (width: 1280, height: 720, bitrate: 4000000),
    (width: null, height: null, bitrate: 64000),
  ];

  test('selects automatic quality when nothing is requested', () {
    expect(selectHlsLevel(levels), -1);
    expect(selectHlsLevel(levels, width: 0, height: 0, bitrate: 0), -1);
  });

  test('selects the level with the requested size', () {
    expect(selectHlsLevel(levels, width: 640, height: 360), 0);
  });

  test('selects the closest bitrate among levels of the same size', () {
    expect(selectHlsLevel(levels, width: 1280, height: 720, bitrate: 3900000), 2);
  });

  test('selects by bitrate alone', () {
    expect(selectHlsLevel(levels, bitrate: 64000), 3);
  });

  test('falls back to automatic quality when no level has the size', () {
    expect(selectHlsLevel(levels, width: 1920, height: 1080), -1);
    expect(selectHlsLevel(const <HlsLevelInfo>[], height: 720), -1);
  });
}
