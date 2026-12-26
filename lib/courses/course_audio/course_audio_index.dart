import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:words625/core/enums.dart';
import 'package:words625/courses/course_audio/course_audio_site.dart';

/// Which lesson lines have a recording, per language: a line to its MP3's
/// address. Fetched once per language and kept for the session.
class CourseAudioIndex {
  CourseAudioIndex({http.Client? client, DateTime Function()? clock})
    : _client = client ?? http.Client(),
      _clock = clock ?? DateTime.now;

  final http.Client _client;
  final DateTime Function() _clock;

  /// How long to leave a site that could not be reached before asking again,
  /// so an offline device or a site that does not exist yet is not asked
  /// once per line.
  static const retryAfter = Duration(minutes: 2);
  final Map<TargetLanguage, DateTime> _unreachableSince = {};
  final Map<TargetLanguage, Future<Map<String, String>>> _loading = {};
  final Map<TargetLanguage, Map<String, String>> _loaded = {};

  /// Starts fetching [language]'s index, so the first tap does not wait on
  /// it. Safe to call as often as you like.
  Future<void> load(TargetLanguage language) => _index(language);

  /// The recording of [text], if [language]'s index has arrived and lists it.
  String? addressOf(String text, TargetLanguage language) =>
      _loaded[language]?[CourseAudioSite.key(text)];

  /// The recording of [text], fetching the index first if need be; null when
  /// there is none, or the site cannot be reached.
  ///
  /// A tap waits at most [patience] for an index still on its way: past that
  /// the device voice reads now, and the recording plays next time.
  Future<String?> resolve(
    String text,
    TargetLanguage language, {
    Duration patience = const Duration(milliseconds: 1500),
  }) async {
    await _index(language).timeout(patience, onTimeout: () => const {});
    return addressOf(text, language);
  }

  Future<Map<String, String>> _index(TargetLanguage language) {
    final since = _unreachableSince[language];
    if (since != null && _clock().difference(since) < retryAfter) {
      return Future.value(const {});
    }
    return _loading[language] ??= _fetch(language);
  }

  Future<Map<String, String>> _fetch(TargetLanguage language) async {
    final base = CourseAudioSite.baseFor(language);
    try {
      final response = await _client
          .get(Uri.parse('${base}index.json'))
          .timeout(const Duration(seconds: 8));
      // No site yet for this language: nothing recorded, and nothing to retry.
      if (response.statusCode == 404) return _loaded[language] = const {};
      if (response.statusCode != 200) {
        throw http.ClientException('HTTP ${response.statusCode}');
      }
      final index = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
      return _loaded[language] = {
        for (final MapEntry(:key, :value) in (index['files'] as Map).entries)
          key as String: '$base$value',
      };
    } catch (_) {
      // Offline, or a bad moment: the device voice reads for now, and the
      // next lesson tries again.
      _loading.remove(language);
      _unreachableSince[language] = _clock();
      return const {};
    }
  }
}
