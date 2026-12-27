import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/story/shelf/story_shelf.dart';
import 'package:words625/views/theme.dart';

void main() {
  testWidgets('the story info button explains visual and audio learning', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    debugResetStreamingSharedPreferencesInstance();
    final preferences = await StreamingSharedPreferences.instance;
    final language = LanguageProvider(AppPrefs(preferences));

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => language,
        child: MaterialApp(
          theme: VarnamalaTheme.lightTheme,
          home: const Scaffold(body: StoryShelf()),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.text(
        'Watch, listen, and follow Dev through the city while picking up '
        'Kannada in context.',
      ),
      findsOneWidget,
    );

    language.setLanguage(TargetLanguage.odia);
    await tester.pumpAndSettle();
    expect(find.text('Sourav in Bhubaneswar'), findsOneWidget);
    language.setLanguage(TargetLanguage.telugu);
    await tester.pumpAndSettle();
    expect(find.text('Simran in Hyderabad'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('story-info')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('A story you can learn from'), findsOneWidget);
    expect(find.text('See what the words mean'), findsOneWidget);
    expect(find.text('Hear the whole exchange'), findsOneWidget);
    expect(find.text('Read without getting stuck'), findsOneWidget);
    expect(find.text('Remember the situation'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
