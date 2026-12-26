import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/courses/alphabets/letter_strokes.dart';
import 'package:words625/courses/alphabets/resource.dart';
import 'package:words625/views/characters/tracing_pad.dart';
import 'package:words625/views/theme_palette.dart';

void main() {
  // Every script with a stroke file: each letter it teaches has a path, and
  // every path stays inside the square. STROKE_PREVIEW=<dir> saves a sheet of
  // each script's letters as drawn: strokes in order red, blue, green, orange,
  // purple, each with a dot where the pen goes down.
  final files = Directory(
    letterStrokesFolder,
  ).listSync().whereType<File>().where((file) => file.path.endsWith('.yaml'));
  for (final file in files) {
    final language = TargetLanguage.values.byName(
      file.uri.pathSegments.last.replaceAll('.yaml', ''),
    );
    test(
      'all ${language.name} letters have drawable, ordered pen paths',
      () async {
        final table = parseLetterStrokes(file.readAsStringSync());
        final letters = getLanguageSounds(language).keys.toList();
        expect(table.keys, unorderedEquals(letters));
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder)..drawColor(Colors.white, BlendMode.src);
        final pen = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round;
        for (final (index, letter) in letters.indexed) {
          final strokes = strokePaths(table[letter]!);
          expect(strokes, isNotEmpty, reason: letter);
          canvas.save();
          canvas.translate((index % 7) * 110.0, (index ~/ 7) * 110.0);
          for (final (order, stroke) in strokes.indexed) {
            expect(stroke.length, greaterThan(0), reason: letter);
            final path = stroke.extractPath(0, stroke.length);
            // A Bezier control point may lie outside the ink's actual bounds.
            for (double distance = 0; distance < stroke.length; distance++) {
              final point = stroke.getTangentForOffset(distance)!.position;
              expect(
                const Rect.fromLTWH(0, 0, 100, 100).contains(point),
                isTrue,
                reason: '$letter at $point',
              );
            }
final ink = _order[order % _order.length];
canvas.drawPath(path, pen..color = ink);
canvas.drawCircle(
  stroke.getTangentForOffset(0)!.position,
  5,
  Paint()..color = ink,
);
          }
          canvas.restore();
        }
        final picture = recorder.endRecording();
        if (Platform.environment['STROKE_PREVIEW'] case final dir?) {
          final rows = (letters.length / 7).ceil();
          final image = await picture.toImage(770, rows * 110);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '$dir/${language.name}.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        }
        picture.dispose();
      },
    );
  }

  testWidgets('guided tracing advances on lift, replays and clears', (
    tester,
  ) async {
    final key = GlobalKey();
    Future<void> show(String letter, bool enabled) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(appPalettes.first, Brightness.light),
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: key,
                child: SizedBox(
                  width: 340,
                  height: 410,
                  child: TracingPad(
                    key: ValueKey(letter),
                    letter: letter,
                    showGuides: enabled,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await tester.runAsync(() => LetterStrokes.instance.load());
    await show('ಫ', true);
    expect(find.text('Stroke 1 of 4'), findsOneWidget);
    if (Platform.environment['STROKE_PREVIEW'] case final dir?) {
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('$dir/pad.png').writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
    await tester.drag(find.byType(TracingPad), const Offset(70, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stroke 2 of 4'));
    await tester.pumpAndSettle();
    expect(find.text('Stroke 2 of 4'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Stroke 1 of 4'), findsOneWidget);
    await show('ಫ', false);
    expect(find.text('ಫ'), findsOneWidget);
    expect(find.byIcon(Icons.replay_rounded), findsNothing);
    // A letter no stroke file describes falls back to the plain glyph.
    await show('ক', true);
    expect(find.text('ক'), findsOneWidget);
  });
}

const _order = [
  Color(0xffd62728),
  Color(0xff1f77b4),
  Color(0xff2ca02c),
  Color(0xffff7f0e),
  Color(0xff9467bd),
  Color(0xff8c564b),
];
