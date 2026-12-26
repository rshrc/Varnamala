import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:words625/views/home/components/bottom_navigator.dart';
import 'package:words625/views/home/components/home_destinations.dart';
import 'package:words625/views/theme_palette.dart';

void main() {
  for (final width in [320.0, 360.0, 390.0, 400.0]) {
    testWidgets(
      'the bottom bar fits all ${HomeDestination.values.length} tabs at $width px',
      (tester) async {
        tester.view.physicalSize = Size(width * 3, 740 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(appPalettes.first, Brightness.light),
            home: Scaffold(
              body: const Center(child: Text('Lesson body')),
              bottomNavigationBar: BottomNavigator(
                currentIndex: 1,
                onPress: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(NavigationDestination), findsNWidgets(5));
        expect(find.text('Script'), findsNothing);
        expect(find.text('Stories'), findsOneWidget);
        expect(
          tester.getTopLeft(find.byType(NavigationBar)).dy,
          greaterThan(640),
        );
        expect(find.text('Lesson body').hitTestable(), findsOneWidget);
      },
    );
  }
}
