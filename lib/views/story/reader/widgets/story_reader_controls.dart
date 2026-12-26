import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/views/story/reader/story_reader_controller.dart';

/// Back, again, pause, and the main button: Start, Next, Finish, Read again,
/// or Next episode.
class StoryReaderControls extends StatelessWidget {
  const StoryReaderControls({super.key, required this.controller});

  final StoryReaderController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final next = c.nextEpisode;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 12),
      child: Row(
        spacing: 8,
        children: [
          if (c.started && !c.finished) ...[
            _ControlButton(
              tooltip: 'Previous line',
              icon: Icons.skip_previous_rounded,
              onPressed: c.index > 0 ? c.previous : null,
            ),
            _ControlButton(
              tooltip: 'Hear it again',
              icon: Icons.replay_rounded,
              onPressed: c.replay,
            ),
            _ControlButton(
              tooltip: c.autoplay ? 'Pause after this line' : 'Play on',
              icon: c.autoplay ? Icons.pause_rounded : Icons.play_arrow_rounded,
              onPressed: c.toggleAutoplay,
            ),
          ],
          if (c.finished && next != null) ...[
            _ControlButton(
              tooltip: 'Read again',
              icon: Icons.replay_rounded,
              onPressed: c.next,
            ),
            Expanded(
              child: FilledButton(
                onPressed: () => context.router.replace(
                  StoryReaderRoute(lang: c.story.telling.lang, episode: next),
                ),
                child: const Text('Next episode'),
              ),
            ),
          ] else
            Expanded(
              child: FilledButton(onPressed: c.next, child: Text(_mainLabel)),
            ),
        ],
      ),
    );
  }

  String get _mainLabel => switch (controller) {
    StoryReaderController(resuming: true) => 'Continue',
    StoryReaderController(started: false) => 'Start',
    StoryReaderController(finished: true) => 'Read again',
    StoryReaderController(atLastLine: true) => 'Finish',
    _ => 'Next',
  };
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: OutlinedButton(
      onPressed: onPressed,
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(50, 54)),
        padding: WidgetStatePropertyAll(EdgeInsets.fromLTRB(0, 6, 0, 10)),
      ),
      child: Icon(icon, size: 24, semanticLabel: tooltip),
    ),
  );
}
