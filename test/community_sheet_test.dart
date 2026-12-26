import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:words625/application/community_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/domain/community/comment.dart';
import 'package:words625/views/courses/components/community_sheet.dart';
import 'package:words625/views/theme_palette.dart';

class _Discussion extends Fake
    with ChangeNotifier
    implements CommunityProvider {
  int subscriptions = 0;
  @override
  Stream<List<CommunityComment>> watch(String thread) {
    subscriptions++;
    return Stream.value([]);
  }

  @override
  Future<void> loadMyVotes(String thread) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = FontLoader('Nunito');
    for (final weight in [500, 700, 800, 900]) {
      font.addFont(rootBundle.load('assets/fonts/Nunito-$weight.ttf'));
    }
    await font.load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  for (final palette in appPalettes) {
    testWidgets('Discussion starters preserve drafts in ${palette.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final discussion = _Discussion();
      await tester.pumpWidget(
        ChangeNotifierProvider<CommunityProvider>.value(
          value: discussion,
          child: MaterialApp(
            theme: buildAppTheme(
              palette,
              palette.id == 'orbit' ? Brightness.dark : Brightness.light,
            ),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => showCommunitySheet(
                    context,
                    language: TargetLanguage.kannada,
                    courseName: 'Greetings',
                    courseId: 'greetings',
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final input = find.byType(TextField);
      final first = find.text('How would you greet a close friend?');
      final second = find.text('What’s a polite way to greet an elder?');
      expect(second.hitTestable(), findsOneWidget);
      await tester.tap(first);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(input).controller!.text,
        'How would you greet a close friend?',
      );
      await tester.tap(second);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(input).controller!.text,
        'What’s a polite way to greet an elder?',
      );
      await tester.enterText(input, 'My own question');
      await tester.tap(second);
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(input).controller!.text,
        'My own question',
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(input).dy, lessThan(420));
      expect(discussion.subscriptions, 1);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(input, findsNothing);
    });
  }
}
