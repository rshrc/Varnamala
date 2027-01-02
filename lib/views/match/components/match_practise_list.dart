import 'package:flutter/material.dart';
import 'package:words625/application/match_provider.dart';
import 'package:words625/views/theme.dart';

/// The words missed this run, each with its meaning, to go over before the
/// next one. They come back sooner in the next game too.
class MatchPractiseList extends StatelessWidget {
  const MatchPractiseList({required this.match, super.key});

  /// Enough to go over at a glance; the deck brings the rest back anyway.
  static const int shown = 6;

  final MatchProvider match;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final words = match.toPractise.take(shown).toList();
    return Card(
      margin: EdgeInsets.zero,
      shape: context.appCardShape(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text('Words to go over', style: text.titleMedium),
          ),
          for (final word in words)
            ListTile(
              onTap: match.canHear(word.word) ? () => match.say(word) : null,
              title: Text(
                word.script ?? word.shown,
                style: text.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              subtitle: Text(
                word.script == null
                    ? word.meaning
                    : '${word.shown} · ${word.meaning}',
                style: text.bodyLarge,
              ),
              trailing: match.canHear(word.word)
                  ? Icon(
                      Icons.volume_up_rounded,
                      color: context.appTextSecondary,
                    )
                  : null,
            ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
