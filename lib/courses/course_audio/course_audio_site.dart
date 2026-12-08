import 'package:words625/core/enums.dart';

/// Where the recorded lesson audio lives, and how a line is looked up.
///
/// Each language has its own Cloudflare Pages site (`tool/course_audio_cdn.rb`):
/// `index.json` maps a line, romanized exactly as the course shows it, to its
/// MP3 on the same site. Lines are recorded from their native script
/// (`course_audio/<language>/`), but the app never needs that script: it
/// looks a line up by the text it already has.
abstract final class CourseAudioSite {
  /// The site address, with `{lang}` for the language code. Override at build
  /// time, for instance to try a preview deployment:
  /// `--dart-define=COURSE_AUDIO_BASE=https://abc123.course-audio-{lang}.pages.dev/`
  static const baseTemplate = String.fromEnvironment(
    'COURSE_AUDIO_BASE',
    defaultValue: 'https://course-audio-{lang}.pages.dev/',
  );

  /// The site serving [language], ending in a slash. The code is the
  /// language half of its speech locale (`kn` for Kannada), which is also its
  /// `code` in course_audio/voices.yaml.
  static String baseFor(TargetLanguage language) {
    final code = language.speechLocale.split('-').first;
    final base = baseTemplate.replaceAll('{lang}', code);
    return base.endsWith('/') ? base : '$base/';
  }

  /// A line as the index spells it: trimmed, inner whitespace collapsed.
  /// Must match `CourseAudio.key` in tool/lib/course_audio.rb.
  static String key(String text) => text.trim().replaceAll(_spaces, ' ');

  static final _spaces = RegExp(r'\s+');
}
