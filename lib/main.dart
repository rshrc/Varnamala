// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:words625/core/app_url_strategy.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/firebase_options.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/app.dart';

Future main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureAppUrlStrategy();
  configureDependencies();

  // Only block the first frame on services used by the whole app.
  await Future.wait<void>([
    setupLocator(),
    Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).then<void>((_) {}),
  ]);

  if (!kIsWeb) {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

    FlutterError.onError = (errorDetails) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  // ProviderScope hosts the Riverpod side of the app while `provider` is
  // strangled out incrementally; see lib/application/theme_notifier.dart.
  runApp(const ProviderScope(child: VarnamalaApp()));
}
