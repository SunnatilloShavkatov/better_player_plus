import 'package:material_ui/material_ui.dart';

/// Common layout of the example pages: what the example shows, the player and the buttons which control it.
class ExamplePage extends StatelessWidget {
  const ExamplePage({
    super.key,
    required this.title,
    required this.description,
    required this.children,
    this.actions = const [],
  });

  static const double maxContentWidth = 720;

  final String title;
  final String description;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExampleDescription(description),
                const SizedBox(height: 16),
                ...children,
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(spacing: 8, runSpacing: 8, children: actions),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Text which explains an example.
class ExampleDescription extends StatelessWidget {
  const ExampleDescription(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Text(text, style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant));
  }
}

/// A player with rounded corners. Without an [aspectRatio] the player sizes itself.
class PlayerFrame extends StatelessWidget {
  const PlayerFrame({super.key, required this.child, this.aspectRatio = 16 / 9, this.label});

  final Widget child;
  final double? aspectRatio;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final double? ratio = aspectRatio;
    final Widget player = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(
        color: Colors.black,
        child: ratio == null ? child : AspectRatio(aspectRatio: ratio, child: child),
      ),
    );
    final String? text = label;
    if (text == null) {
      return player;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        player,
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Button below a player.
class ExampleAction extends StatelessWidget {
  const ExampleAction({super.key, required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) =>
      FilledButton.tonalIcon(onPressed: onPressed, icon: Icon(icon, size: 20), label: Text(label));
}
