import 'package:flutter_web_plugins/url_strategy.dart';

/// Uses normal browser paths (`/story`) instead of hash paths
/// (`/#/story`). Firebase Hosting rewrites these paths to `index.html`.
void configureAppUrlStrategy() => usePathUrlStrategy();
