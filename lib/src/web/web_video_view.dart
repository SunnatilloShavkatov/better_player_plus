import 'package:better_player_plus/src/web/web_video_player.dart';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Shows the `<video>` element of [player].
///
/// The fullscreen route builds a second view of the same player, but an element has only one place
/// in the page. So each view owns an empty container and the player moves its element to the newest
/// one, and back when that view goes away.
class WebVideoView extends StatefulWidget {
  const new(this.player, {super.key});

  final WebVideoPlayer player;

  @override
  State<WebVideoView> createState() => _WebVideoViewState();
}

class _WebVideoViewState extends State<WebVideoView> {
  web.HTMLElement? _container;

  @override
  void dispose() {
    final web.HTMLElement? container = _container;
    if (container != null) {
      widget.player.removeContainer(container);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
    tagName: 'div',
    onElementCreated: (Object element) {
      final web.HTMLElement container = element as web.HTMLElement;
      container.style
        ..width = '100%'
        ..height = '100%'
        ..pointerEvents = 'none';
      if (!mounted) {
        return;
      }
      _container = container;
      widget.player.addContainer(container);
    },
  );
}
