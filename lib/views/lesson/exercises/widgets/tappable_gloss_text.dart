import 'package:flutter/material.dart';
import 'package:words625/application/game_provider.dart';
import 'package:words625/courses/word_dictionary.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/views/lesson/exercises/widgets/gloss_word.dart';

typedef WordMeaningLookup = String? Function(String word);

/// Target-language text whose individual words reveal their dictionary gloss
/// on tap, matching the interaction used by the original lesson renderer.
class TappableGlossText extends StatelessWidget {
  const TappableGlossText({
    required this.text,
    required this.style,
    this.meaningLookup,
    this.onMeaningOpened,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final WordMeaningLookup? meaningLookup;
  final VoidCallback? onMeaningOpened;

  void recordMeaningOpened() {
    onMeaningOpened?.call();
    if (getIt.isRegistered<GameProvider>()) {
      getIt<GameProvider>().bumpStat('wordsTapped');
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = text.trim().split(RegExp(r'\s+'));
    final lookup = meaningLookup ?? getWordMeaning;

    return RichText(
      text: TextSpan(
        children: [
          for (var index = 0; index < words.length; index++) ...[
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: GlossWord(
                key: ValueKey('gloss-$index-${words[index]}'),
                word: words[index],
                meaning: lookup(words[index]),
                style: style,
                onOpened: recordMeaningOpened,
              ),
            ),
            if (index < words.length - 1) const TextSpan(text: ' '),
          ],
        ],
      ),
    );
  }
}
