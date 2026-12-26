import 'package:flutter/material.dart';
import 'package:words625/application/lesson/answer_reveal.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/speech_service.dart';
import 'package:words625/service/word_scripts.dart';
import 'package:words625/views/theme.dart';

/// The right answer, big enough to learn: hear it, read it, see its script.
class AnswerCard extends StatelessWidget {
  const AnswerCard(this.answer, {this.language, super.key});

  final AnswerReveal answer;
  final TargetLanguage? language;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 16, 14),
      decoration: ShapeDecoration(
        color: context.appSurface,
        shape: context.appCardShape(),
      ),
      child: Row(
        children: [
          if (language != null && answer.spoken != null) ...[
            IconButton.filled(
              tooltip: 'Listen to ${answer.spoken}',
              onPressed: () => getIt<SpeechService>().speak(
                answer.spoken!,
                language: language,
              ),
              icon: const Icon(Icons.volume_up_rounded, size: 24),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  answer.text,
                  // A word gets the room; a sentence has to fit.
                  style: answer.text.length > 16
                      ? text.titleMedium
                      : text.headlineSmall,
                ),
                if (answer.meaning case final meaning?)
                  Text(meaning, style: text.bodyMedium?.copyWith(fontSize: 15)),
              ],
            ),
          ),
          FutureBuilder(
            future: loadWordScripts(DefaultAssetBundle.of(context), language),
            builder: (context, scripts) => switch (scripts.data?[answer.text]) {
              final String script => Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  script,
                  style: text.headlineSmall?.copyWith(
                    color: context.appAccent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _ => const SizedBox.shrink(),
            },
          ),
        ],
      ),
    );
  }
}
