import 'package:better_player_plus/src/subtitles/better_player_subtitle.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BetterPlayerSubtitle given malformed input', () {
    test('parses a valid cue with an index', () {
      final subtitle = BetterPlayerSubtitle('1\n00:00:01.000 --> 00:00:02.500\nHello');

      expect(subtitle.index, 1);
      expect(subtitle.start, const Duration(seconds: 1));
      expect(subtitle.end, const Duration(seconds: 2, milliseconds: 500));
      expect(subtitle.texts, ['Hello']);
    });

    test('returns an empty subtitle for a WEBVTT header block instead of a RangeError', () {
      final subtitle = BetterPlayerSubtitle('WEBVTT\nKind: captions\nLanguage: en');

      expect(subtitle.start, isNull);
      expect(subtitle.end, isNull);
    });

    test('maps a non-numeric timestamp to zero instead of a null-check TypeError', () {
      final subtitle = BetterPlayerSubtitle('1\naa:bb:cc.ddd --> 00:00:02.000\nText');

      expect(subtitle.start, Duration.zero);
      expect(subtitle.end, const Duration(seconds: 2));
    });
  });
}
