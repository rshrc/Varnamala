import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/views/courses/components/course_stop.dart';
import 'package:words625/views/theme.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final id in ['lagoon', 'orbit']) {
      testWidgets('$id uses its own path artwork in $brightness', (
        tester,
      ) async {
        int visits = 0;
        for (var index = 0; index < 6; index++) {
          await tester.pumpWidget(
            MaterialApp(
              theme: buildAppTheme(paletteById(id), brightness),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: SizedBox(
                    width: 340,
                    child: CourseStop(
                      title: 'First Words',
                      courseId: 'words',
                      index: index,
                      current: index == 0,
                      locked: index > 1,
                      complete: false,
                      done: 0,
                      total: 15,
                      onOpen: () => visits++,
                      onHint: () {},
                      onDiscuss: () {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final assets = tester
              .widgetList<SvgPicture>(find.byType(SvgPicture))
              .map(
                (picture) => (picture.bytesLoader as SvgAssetLoader).assetName,
              )
              .toList();
          if (id == 'orbit') {
            final world = [
              'saturn',
              'tide',
              'moon',
              'ember',
              'ice',
              'star',
            ][index];
            expect(assets, ['assets/images/scene_$world.svg']);
          } else {
            expect(
              assets,
              containsAll([
                'assets/images/scene_lagoon.svg',
                'assets/images/scene_shop.svg',
              ]),
            );
          }
          if (index == 0) await tester.tap(find.text('Start'));
          expect(tester.takeException(), isNull);
        }
        expect(visits, 1);
      });
    }
  }
}
