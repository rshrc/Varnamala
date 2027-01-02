import 'package:flutter/material.dart';
import 'package:words625/domain/story.dart';
import 'package:words625/views/story/reader/widgets/story_word_gloss.dart';
import 'package:words625/views/theme.dart';

/// Where a line sits relative to the one being read.
enum StoryLineState { past, current, upcoming }

/// Which side of the page a line sits on: the side its speaker stands on in
/// the picture, so the words come from where the person is. Narration sits
/// in the middle.
enum StoryLineSide { left, right, centre }

/// One beat's sentence, in English letters, under the spotlight.
///
/// Speech sits in a card on its speaker's side; narration has none. The
/// spotlight has two layers: the whole line fades by where it sits (past
/// 60%, current full, upcoming 35%), and inside the current line a soft band
/// sits behind the phrase chunk being read, which trains reading in phrases
/// rather than word by word.
///
/// Words linked to something in the picture carry a thin underline in that
/// object's colour, and tapping one plays its cue.
class StoryLineView extends StatelessWidget {
  const StoryLineView({
    required this.speaker,
    required this.line,
    required this.state,
    this.side = StoryLineSide.left,
    this.showSpeaker = true,
    required this.activeChunk,
    required this.spelling,
    required this.linkColorFor,
    required this.onWordTap,
    this.onWordHeld,
    this.showTranslation = true,
    super.key,
  });

  final String speaker;
  final StoryLine line;
  final StoryLineState state;
  final StoryLineSide side;

  /// False when the line before is the same person's: one name heads a run
  /// of their lines, the way a chat groups messages.
  final bool showSpeaker;

  /// Index into [StoryLine.chunks] of the phrase being read; only meaningful
  /// for the current line.
  final int activeChunk;
  final StorySpelling spelling;
  final Color? Function(String cue) linkColorFor;
  final void Function(StoryToken token) onWordTap;

  /// A long press: the meaning shows, and this says the word.
  final void Function(StoryToken token)? onWordHeld;

  /// The faint English line beneath the words.
  final bool showTranslation;

  static const _opacity = {
    StoryLineState.past: 0.6,
    StoryLineState.current: 1.0,
    StoryLineState.upcoming: 0.35,
  };

  @override
  Widget build(BuildContext context) {
    final punctuation = line.trailingPunctuation();
    final opening = line.leadingPunctuation();
    final text = Theme.of(context).textTheme;
    final narration = side == StoryLineSide.centre;
    final current = state == StoryLineState.current;
    final reading = text.titleLarge!.copyWith(
      fontSize: 19,
      height: 1.5,
      fontWeight: FontWeight.w700,
      color: narration ? context.appTextSecondary : null,
    );

    final (cross, wrap, textAlign) = switch (side) {
      StoryLineSide.left => (
        CrossAxisAlignment.start,
        WrapAlignment.start,
        TextAlign.start,
      ),
      StoryLineSide.right => (
        CrossAxisAlignment.end,
        WrapAlignment.end,
        TextAlign.end,
      ),
      StoryLineSide.centre => (
        CrossAxisAlignment.center,
        WrapAlignment.center,
        TextAlign.center,
      ),
    };

    final words = Column(
      crossAxisAlignment: cross,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: wrap,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (var c = 0; c < line.chunks.length; c++)
              _Chunk(
                active: current && c == activeChunk,
                children: [
                  for (final (i, index) in line.chunks[c].indexed)
                    _Word(
                      token: line.tokens[index],
                      spelling: spelling,
                      text:
                          opening[index] +
                          spelling.show(line.tokens[index].roman) +
                          punctuation[index] +
                          (i < line.chunks[c].length - 1 ? ' ' : ''),
                      style: reading,
                      link: line.tokens[index].cue == null
                          ? null
                          : linkColorFor(line.tokens[index].cue!),
                      onTap: () => onWordTap(line.tokens[index]),
                      onHeld: onWordHeld == null
                          ? null
                          : () => onWordHeld!(line.tokens[index]),
                    ),
                ],
              ),
          ],
        ),
        if (showTranslation && line.translation != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              line.translation!,
              textAlign: textAlign,
              style: text.bodyMedium?.copyWith(height: 1.3),
            ),
          ),
      ],
    );

    return AnimatedOpacity(
      opacity: _opacity[state]!,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      child: Padding(
        padding: EdgeInsets.only(
          top: showSpeaker ? 12 : 6,
          left: side == StoryLineSide.right ? 32 : 0,
          right: side == StoryLineSide.left ? 32 : 0,
        ),
        child: Column(
          crossAxisAlignment: cross,
          children: [
            if (showSpeaker && speaker.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 3),
                child: Text(
                  speaker,
                  style: text.labelMedium?.copyWith(
                    color: current ? context.appAccent : null,
                  ),
                ),
              ),
            if (narration)
              words
            else
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                decoration: ShapeDecoration(
                  color: current
                      ? context.appTint(context.appAccent, .08)
                      : context.appSurface,
                  shape: context.appCardShape(
                    accent: current ? context.appAccent : null,
                  ),
                ),
                child: words,
              ),
          ],
        ),
      ),
    );
  }
}

class _Chunk extends StatelessWidget {
  const _Chunk({required this.active, required this.children});

  final bool active;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: active
            ? context.appWarning.withValues(alpha: 0.2)
            : context.appWarning.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(8),
      ),
      // Wraps, so a long phrase breaks on a small phone.
      child: Wrap(children: children),
    );
  }
}

class _Word extends StatelessWidget {
  const _Word({
    required this.token,
    required this.spelling,
    required this.text,
    required this.style,
    required this.link,
    required this.onTap,
    this.onHeld,
  });

  final StoryToken token;
  final StorySpelling spelling;
  final String text;
  final TextStyle style;
  final Color? link;
  final VoidCallback onTap;
  final VoidCallback? onHeld;

  @override
  Widget build(BuildContext context) {
    // The meaning, on a long press (phone) or a hover (web). Tapping stays
    // what it was - hear the word, see its picture move - so peeking at a
    // gloss is a separate, deliberate act.
    return Tooltip(
      richMessage: storyGloss(token, spelling),
      triggerMode: TooltipTriggerMode.longPress,
      // Fires on the long press only; a hover shows the meaning silently.
      onTriggered: onHeld,
      waitDuration: const Duration(milliseconds: 350),
      showDuration: const Duration(seconds: 4),
      preferBelow: false,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Text(
          text,
          style: link == null
              ? style
              : style.copyWith(
                  decoration: TextDecoration.underline,
                  decorationColor: link,
                  decorationThickness: 2,
                ),
        ),
      ),
    );
  }
}
