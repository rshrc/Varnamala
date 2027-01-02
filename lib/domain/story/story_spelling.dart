/// How roman text is shown. The same data renders both ways.
enum StorySpelling {
  /// Reads like a text message: no capitals, nasals spelled out.
  casual,

  /// Capitals for retroflex sounds, for learners who want them.
  precise,

  /// A language with a spelling of its own (Spanish, Italian, German,
  /// French): the word exactly as it is written, capitals and accents kept.
  asWritten;

  /// The spelling a telling in [script] starts in.
  static StorySpelling forScript(String script) =>
      script == 'Latn' ? StorySpelling.asWritten : StorySpelling.casual;

  /// [precise] roman text as this spelling shows it.
  ///
  /// Casual drops the retroflex capitals and spells a nasalised vowel
  /// (`chale~ge`) with an `n` (`chalenge`).
  String show(String precise) => switch (this) {
    StorySpelling.precise || StorySpelling.asWritten => precise,
    StorySpelling.casual => precise.replaceAll('~', 'n').toLowerCase(),
  };
}
