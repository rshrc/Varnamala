// Render the real writing screen with local preferences for README captures.
// No account, network-backed learner data or production route changes.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/application/character_provider.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/core/enums.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/characters/character_drawing.dart';
import 'package:words625/views/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = AppPrefs(await StreamingSharedPreferences.instance);
  getIt.registerSingleton<AppPrefs>(prefs);
  final (language, letter) = switch (Uri.base.queryParameters['script']) {
    'tamil' => (TargetLanguage.tamil, 'அ'),
    'malayalam' => (TargetLanguage.malayalam, 'ക'),
    _ => (TargetLanguage.kannada, 'ಆ'),
  };
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LanguageProvider(prefs)..setLanguage(language),
        ),
        ChangeNotifierProvider(create: (_) => CharacterProvider()),
      ],
      child: MaterialApp(
        theme: VarnamalaTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: VowelAndConsonantLearningPage(
          mode: CharacterLearningMode.random,
          startAt: letter,
        ),
      ),
    ),
  );
}
