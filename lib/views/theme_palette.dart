// Dart imports:
import 'dart:math';

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:words625/views/raised_border.dart';

/// Bundled in `assets/fonts`, so headings use a drawn bold on every platform.
const String appFontFamily = 'Nunito';

enum AppScene { lagoon, orbit }

/// The app's semantic colours that Material's [ColorScheme] has no slot for.
///
/// Carried on [ThemeData.extensions] so every `context.appSuccess`-style
/// lookup resolves against the palette the learner picked, instead of being
/// hardcoded per brightness. Flutter lerps this during a theme change, so
/// switching palettes animates rather than snapping.
@immutable
class VarnamalaColors extends ThemeExtension<VarnamalaColors> {
  const VarnamalaColors({
    this.scene,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    required this.violet,
    required this.shadowTint,
    required this.cardEdge,
    required this.pathGradient,
    required this.coursePalette,
  });

  // Bare Material widgets outside the app have no scene extension.
  final AppScene? scene;
  bool get illustrated => scene != null;

  final Color info;

  /// Reserved for "you got it right". Stays in the green family in every
  /// palette so the meaning survives a change of theme.
  final Color success;
  final Color warning;

  /// Reserved for "that was wrong". Stays in the red family for the same
  /// reason as [success].
  final Color danger;
  final Color violet;

  /// Tints the soft shadows under bars and cards so they belong to the palette
  /// rather than being a grey smudge.
  final Color shadowTint;

  /// The lower edge of cards and secondary buttons (see [RaisedBorder]).
  final Color cardEdge;

  /// The wash behind the course path.
  final LinearGradient pathGradient;

  /// Colours for the course nodes on the path, in order.
  ///
  /// The path is the screen people actually spend their time on, so it has to
  /// belong to the palette. These are spread around the palette's own hue
  /// rather than taken from the course JSON, which is what previously left the
  /// tree stuck on the same teal no matter which theme was chosen.
  final List<Color> coursePalette;

  /// The colour for the course at [index] on the path.
  Color courseColor(int index) =>
      coursePalette[index.abs() % coursePalette.length];

  @override
  VarnamalaColors copyWith({
    AppScene? scene,
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
    Color? violet,
    Color? shadowTint,
    Color? cardEdge,
    LinearGradient? pathGradient,
    List<Color>? coursePalette,
  }) => VarnamalaColors(
    scene: scene ?? this.scene,
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    violet: violet ?? this.violet,
    shadowTint: shadowTint ?? this.shadowTint,
    cardEdge: cardEdge ?? this.cardEdge,
    pathGradient: pathGradient ?? this.pathGradient,
    coursePalette: coursePalette ?? this.coursePalette,
  );

  @override
  VarnamalaColors lerp(VarnamalaColors? other, double t) {
    if (other == null) return this;
    return VarnamalaColors(
      scene: t < .5 ? scene : other.scene,
      info: Color.lerp(info, other.info, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      violet: Color.lerp(violet, other.violet, t)!,
      shadowTint: Color.lerp(shadowTint, other.shadowTint, t)!,
      cardEdge: Color.lerp(cardEdge, other.cardEdge, t)!,
      pathGradient: LinearGradient.lerp(pathGradient, other.pathGradient, t)!,
      coursePalette: [
        for (var i = 0; i < coursePalette.length; i++)
          Color.lerp(
            coursePalette[i],
            other.coursePalette[i % other.coursePalette.length],
            t,
          )!,
      ],
    );
  }
}

/// A recipe for one theme, described by hue relationships rather than a list
/// of hand-picked hex codes.
///
/// Every colour the app uses is derived from these few anchors at fixed
/// lightness targets, so a new palette is a handful of numbers and the
/// contrast guarantees come along automatically (see
/// `test/theme_contrast_test.dart`, which checks every palette in both modes).
@immutable
class AppPalette {
  const AppPalette({
    required this.id,
    required this.name,
    required this.description,
    required this.primaryHue,
    required this.secondaryHue,
    required this.neutralHue,
    this.chroma = 1.0,
    this.neutralChroma = 1.0,
    this.infoHue = 205,
    this.violetHue = 280,
    required this.scene,
    this.highContrast = false,
  });

  /// Stored in preferences; never change one once it has shipped.
  final String id;
  final String name;
  final String description;

  final double primaryHue;
  final double secondaryHue;

  /// Hue that tints the greys, backgrounds and borders. Tinted neutrals are
  /// what make a palette read as one family rather than colours on grey.
  final double neutralHue;

  /// Overall saturation multiplier, so a palette can be muted without
  /// redefining every tone.
  final double chroma;
  final double neutralChroma;

  final double infoHue;
  final double violetHue;

  /// Pushes text and borders further from the background, for learners who
  /// need more separation than a decorative palette gives.
  final bool highContrast;
  final AppScene scene;

  // Quick picks show the reference design first. Appearance can still be
  // changed independently, including following system brightness.
  ThemeMode get suggestedMode => switch (scene) {
    AppScene.lagoon => ThemeMode.light,
    AppScene.orbit => ThemeMode.dark,
  };
}

/// True for hues that only look like themselves when they are light.
///
/// Amber, saffron and gold have their character at high lightness; dragged
/// down far enough for white text to sit on them they simply become brown.
/// Those hues stay bright and take dark text instead (see [onColorFor]).
bool _isLuminousHue(double hue) {
  final h = hue % 360;
  return h >= 25 && h <= 100;
}

Color _tone(double hue, double saturation, double lightness) =>
    HSLColor.fromAHSL(
      1,
      hue % 360,
      saturation.clamp(0.0, 1.0),
      lightness.clamp(0.0, 1.0),
    ).toColor();

/// Near-black or white, whichever actually contrasts more with [background].
///
/// Picking by measured contrast rather than a lightness threshold matters for
/// mid-tone fills like gold or violet, where a guess lands on the wrong side
/// and quietly ships unreadable text.
///
/// Public because any widget that chooses its own fill - a button that turns
/// green or red, say - has to choose its own label colour too. Reaching for
/// `colorScheme.onPrimary` there is the exact mistake this exists to prevent:
/// that is the colour that reads on *primary*, and it goes unreadable the
/// moment the fill is anything else.
Color onColorFor(Color background) {
  const dark = Color(0xFF0B0E12);
  final backgroundLuminance = background.computeLuminance();
  final onWhite = 1.05 / (backgroundLuminance + 0.05);
  final onDark =
      (backgroundLuminance + 0.05) / (dark.computeLuminance() + 0.05);
  return onWhite >= onDark ? Colors.white : dark;
}

/// The solid lower edge under a button filled with [fill].
Color edgeColorFor(Color fill) {
  final hsl = HSLColor.fromColor(fill);
  return hsl
      .withSaturation(hsl.saturation * .8)
      // A fixed step, but never so far that a deep fill gets a black edge.
      .withLightness(max(hsl.lightness - .17, hsl.lightness * .68))
      .toColor();
}

/// A raised button filled with [fill]. The label moves with the face when it
/// is pressed.
ButtonStyle raisedButtonStyle({
  required Color fill,
  required Color label,
  required Color disabledFill,
  required Color disabledLabel,
  Color? edge,
  BorderSide side = BorderSide.none,
}) {
  const depth = 4.0;
  const sink = 3.0;
  bool down(Set<WidgetState> states) => states.contains(WidgetState.pressed);
  bool off(Set<WidgetState> states) => states.contains(WidgetState.disabled);
  return ButtonStyle(
    // The fill changes at once, so a slow label would vanish into it when a
    // button turns on.
    animationDuration: const Duration(milliseconds: 60),
    minimumSize: const WidgetStatePropertyAll(Size(64, 54)),
    // The extra space below keeps the label centred on the face.
    padding: const WidgetStatePropertyAll(
      EdgeInsets.fromLTRB(20, 10, 20, 10 + depth),
    ),
    elevation: const WidgetStatePropertyAll(0),
    backgroundColor: WidgetStateProperty.resolveWith(
      (states) => off(states) ? disabledFill : fill,
    ),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) => off(states) ? disabledLabel : label,
    ),
    iconColor: WidgetStateProperty.resolveWith(
      (states) => off(states) ? disabledLabel : label,
    ),
    overlayColor: WidgetStatePropertyAll(label.withValues(alpha: .08)),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(
        fontFamily: appFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    ),
    shape: WidgetStateProperty.resolveWith(
      (states) => RaisedBorder(
        side: off(states) ? BorderSide.none : side,
        edge: off(states) ? disabledFill : edge ?? edgeColorFor(fill),
        radius: AppRadius.large,
        depth: depth,
        sink: down(states) ? sink : 0,
      ),
    ),
    foregroundBuilder: (context, states, child) => Transform.translate(
      offset: Offset(0, down(states) ? sink : 0),
      child: child,
    ),
  );
}

/// Shrinks a themed button to sit inside a card.
const ButtonStyle compactButton = ButtonStyle(
  minimumSize: WidgetStatePropertyAll(Size(64, 44)),
  padding: WidgetStatePropertyAll(EdgeInsets.fromLTRB(16, 6, 16, 10)),
  textStyle: WidgetStatePropertyAll(
    TextStyle(
      fontFamily: appFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w800,
    ),
  ),
);

/// The first preset is also the fallback for retired preference IDs.
const List<AppPalette> appPalettes = [
  AppPalette(
    id: 'lagoon',
    name: 'Lagoon',
    description: 'Coastal islands and blue accents',
    scene: AppScene.lagoon,
    primaryHue: 218,
    secondaryHue: 171,
    neutralHue: 207,
    infoHue: 216,
    violetHue: 249,
  ),
  AppPalette(
    id: 'orbit',
    name: 'Orbit',
    description: 'Floating worlds and lavender accents',
    scene: AppScene.orbit,
    primaryHue: 253,
    secondaryHue: 172,
    neutralHue: 236,
    infoHue: 210,
    violetHue: 276,
  ),
];

AppPalette paletteById(String id) => appPalettes.firstWhere(
  (palette) => palette.id == id,
  orElse: () => appPalettes.first,
);

/// Border radii, shared by every palette.
abstract final class AppRadius {
  static const double small = 8.0;
  static const double medium = 12.0;
  static const double large = 16.0;
  static const double xLarge = 24.0;
  static const double round = 100.0;
}

TextTheme _textTheme(Color primary, Color secondary, Color hint) {
  TextStyle style(Color color, FontWeight weight, [double? spacing]) =>
      TextStyle(
        fontFamily: appFontFamily,
        color: color,
        fontWeight: weight,
        letterSpacing: spacing ?? 0,
      );
  const heavy = FontWeight.w900;
  const strong = FontWeight.w800;
  const normal = FontWeight.w500;
  return TextTheme(
    displayLarge: style(primary, heavy, -1),
    displayMedium: style(primary, heavy, -1),
    displaySmall: style(primary, heavy, -.8),
    headlineLarge: style(primary, heavy, -.7),
    headlineMedium: style(primary, heavy, -.6).copyWith(fontSize: 30),
    headlineSmall: style(primary, heavy, -.4),
    titleLarge: style(primary, strong, -.3).copyWith(fontSize: 20),
    titleMedium: style(primary, strong, -.1),
    titleSmall: style(primary, strong),
    bodyLarge: style(primary, normal),
    bodyMedium: style(secondary, normal),
    bodySmall: style(hint, normal),
    labelLarge: style(primary, strong),
    labelMedium: style(secondary, FontWeight.w700),
    labelSmall: style(hint, FontWeight.w700),
  );
}

/// Builds the full theme for one palette in one brightness.
ThemeData buildAppTheme(AppPalette palette, Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final c = palette.chroma;
  final nc = palette.neutralChroma;
  final hc = palette.highContrast;

  Color accent(double hue) =>
      isDark ? _tone(hue, 0.90 * c, 0.74) : _tone(hue, 0.86 * c, 0.52);

  // Right, wrong and reward look the same in both palettes. They are picked by
  // hand because one lightness for every hue turns gold into brown and red
  // into brick. `theme_contrast_test.dart` holds them to 3:1 on a card, and
  // keeps right and wrong apart in lightness as well as hue.
  final success = isDark ? const Color(0xFF3DDC84) : const Color(0xFF12A150);
  final danger = isDark ? const Color(0xFFFF6B7D) : const Color(0xFFDB2B47);
  final warning = isDark ? const Color(0xFFFFC53D) : const Color(0xFFD07200);

  final lagoon = palette.scene == AppScene.lagoon;
  final orbit = palette.scene == AppScene.orbit;
  final Color primary = lagoon
      ? (isDark ? const Color(0xFF89C5FF) : const Color(0xFF1765EC))
      : (isDark ? const Color(0xFFBFB0FF) : const Color(0xFF5943BF));
  final Color secondary = isDark
      ? _tone(palette.secondaryHue, 0.78 * c, 0.68)
      : _tone(
          palette.secondaryHue,
          0.80 * c,
          _isLuminousHue(palette.secondaryHue) ? 0.52 : 0.345,
        );
  final Color tertiary = accent(palette.violetHue);

  final Color primaryContainer = isDark
      ? _tone(palette.primaryHue, 0.55 * c, 0.24)
      : _tone(palette.primaryHue, 0.72 * c, 0.88);
  // The selected tab, on the pale container: the accent itself where it is
  // legible there, otherwise ink.
  final Color onPrimaryContainer = isDark
      ? primary
      : onColorFor(primaryContainer) == Colors.white
      ? Colors.white
      : _tone(palette.primaryHue, 0.84 * c, 0.34);
  final Color secondaryContainer = isDark
      ? _tone(palette.secondaryHue, 0.52 * c, 0.24)
      : _tone(palette.secondaryHue, 0.70 * c, 0.88);
  final Color tertiaryContainer = isDark
      ? _tone(palette.violetHue, 0.52 * c, 0.24)
      : _tone(palette.violetHue, 0.70 * c, 0.89);

  // Fixed roles deliberately do not change with brightness. Components that
  // use them (for example a branded badge shared by light and dark cards)
  // should not change identity when the app switches mode.
  Color fixed(double hue) => _tone(hue, 0.70 * c, 0.88);
  Color fixedDim(double hue) => _tone(hue, 0.72 * c, 0.74);
  Color onFixed(double hue) => _tone(hue, 0.58 * c, 0.11);
  Color onFixedVariant(double hue) => _tone(hue, 0.52 * c, 0.25);

  final Color dangerContainer = isDark
      ? _tone(350, 0.45, 0.25)
      : _tone(350, 0.90, 0.94);

  // Material 3 needs an actual surface ladder. Previously nearly every role
  // fell back to `surface`, while container/highest were the exact same
  // colour. Cards, sheets, menus and disabled controls consequently collapsed
  // into one slab. Keep every rung neutral-tinted but visibly distinct.
  final Color surface = lagoon
      ? (isDark ? const Color(0xFF152F44) : Colors.white)
      : (isDark ? const Color(0xFF232646) : const Color(0xFFFCFBFF));
  final Color scaffold = lagoon
      ? (isDark ? const Color(0xFF0B2032) : Colors.white)
      : (isDark ? const Color(0xFF151733) : const Color(0xFFF4F3FF));
  final Color surfaceDim = isDark
      ? _tone(palette.neutralHue, 0.34 * nc, 0.065)
      : _tone(palette.neutralHue, 0.24 * nc, hc ? 0.82 : 0.87);
  final Color surfaceBright = isDark
      ? _tone(palette.neutralHue, 0.22 * nc, hc ? 0.30 : 0.24)
      : _tone(palette.neutralHue, 0.24 * nc, 0.995);
  final Color surfaceContainerLowest = isDark
      ? _tone(palette.neutralHue, 0.36 * nc, 0.045)
      : _tone(palette.neutralHue, 0.18 * nc, 1.0);
  final Color surfaceContainerLow = isDark
      ? _tone(palette.neutralHue, 0.31 * nc, 0.12)
      : _tone(palette.neutralHue, 0.32 * nc, 0.972);
  final Color surfaceContainer = isDark
      ? _tone(palette.neutralHue, 0.29 * nc, 0.145)
      : _tone(palette.neutralHue, 0.34 * nc, 0.952);
  final Color surfaceContainerHigh = isDark
      ? _tone(palette.neutralHue, 0.27 * nc, 0.18)
      : _tone(palette.neutralHue, 0.32 * nc, 0.93);
  final Color surfaceContainerHighest = isDark
      ? _tone(palette.neutralHue, 0.25 * nc, hc ? 0.27 : 0.22)
      : _tone(palette.neutralHue, 0.30 * nc, hc ? 0.86 : 0.90);

  final Color onSurface = lagoon && !isDark
      ? const Color(0xFF123554)
      : orbit && isDark
      ? const Color(0xFFF5F4FF)
      : isDark
      ? _tone(palette.neutralHue, 0.10 * nc, hc ? 0.99 : 0.95)
      : _tone(palette.neutralHue, 0.28 * nc, hc ? 0.06 : 0.14);
  final Color onSurfaceVariant = lagoon && !isDark
      ? const Color(0xFF506B81)
      : orbit && isDark
      ? const Color(0xFFB5B8DA)
      : isDark
      ? _tone(palette.neutralHue, 0.10 * nc, hc ? 0.88 : 0.76)
      : _tone(palette.neutralHue, 0.16 * nc, hc ? 0.24 : 0.36);
  final Color hint = isDark
      ? _tone(palette.neutralHue, 0.09 * nc, hc ? 0.78 : 0.64)
      : _tone(palette.neutralHue, 0.12 * nc, hc ? 0.34 : 0.48);

  final Color outlineVariant = lagoon
      ? (isDark ? const Color(0xFF355671) : const Color(0xFFD2E2EF))
      : (isDark ? const Color(0xFF484B73) : const Color(0xFFDAD9EB));
  final Color cardEdge = lagoon
      ? (isDark ? const Color(0xFF274459) : const Color(0xFFC3D9E8))
      : (isDark ? const Color(0xFF3A3D66) : const Color(0xFFCBC9E2));
  final Color outline = isDark
      ? _tone(palette.neutralHue, 0.12 * nc, hc ? 0.62 : 0.44)
      : _tone(palette.neutralHue, 0.16 * nc, hc ? 0.44 : 0.62);

  final Color inverseSurface = isDark
      ? _tone(palette.neutralHue, 0.12 * nc, 0.91)
      : _tone(palette.neutralHue, 0.28 * nc, 0.20);
  final Color onInverseSurface = isDark
      ? _tone(palette.neutralHue, 0.28 * nc, 0.18)
      : _tone(palette.neutralHue, 0.10 * nc, 0.96);
  final Color inversePrimary = isDark
      ? _tone(palette.primaryHue, 0.76 * c, 0.34)
      : _tone(palette.primaryHue, 0.72 * c, 0.76);

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: primary,
    onPrimary: onColorFor(primary),
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    primaryFixed: fixed(palette.primaryHue),
    primaryFixedDim: fixedDim(palette.primaryHue),
    onPrimaryFixed: onFixed(palette.primaryHue),
    onPrimaryFixedVariant: onFixedVariant(palette.primaryHue),
    secondary: secondary,
    onSecondary: onColorFor(secondary),
    secondaryContainer: secondaryContainer,
    onSecondaryContainer: onColorFor(secondaryContainer),
    secondaryFixed: fixed(palette.secondaryHue),
    secondaryFixedDim: fixedDim(palette.secondaryHue),
    onSecondaryFixed: onFixed(palette.secondaryHue),
    onSecondaryFixedVariant: onFixedVariant(palette.secondaryHue),
    tertiary: tertiary,
    onTertiary: onColorFor(tertiary),
    tertiaryContainer: tertiaryContainer,
    onTertiaryContainer: onColorFor(tertiaryContainer),
    tertiaryFixed: fixed(palette.violetHue),
    tertiaryFixedDim: fixedDim(palette.violetHue),
    onTertiaryFixed: onFixed(palette.violetHue),
    onTertiaryFixedVariant: onFixedVariant(palette.violetHue),
    error: danger,
    onError: onColorFor(danger),
    errorContainer: dangerContainer,
    onErrorContainer: onColorFor(dangerContainer),
    surface: surface,
    onSurface: onSurface,
    surfaceDim: surfaceDim,
    surfaceBright: surfaceBright,
    surfaceContainerLowest: surfaceContainerLowest,
    surfaceContainerLow: surfaceContainerLow,
    surfaceContainer: surfaceContainer,
    surfaceContainerHigh: surfaceContainerHigh,
    surfaceContainerHighest: surfaceContainerHighest,
    onSurfaceVariant: onSurfaceVariant,
    outline: outline,
    outlineVariant: outlineVariant,
    shadow: const Color(0xFF000000),
    scrim: const Color(0xFF000000),
    inverseSurface: inverseSurface,
    onInverseSurface: onInverseSurface,
    inversePrimary: inversePrimary,
    surfaceTint: primary,
  );

  // Course nodes fan out around the palette's own hue. The golden-angle step
  // keeps neighbouring courses clearly different without any of them wandering
  // out of the family, so the whole path reads as one theme.
  const courseCount = 12;
  // Asymmetric on purpose: a span centred on the primary reaches equally far
  // into the hues on either side, which is how Marigold ended up with magenta
  // nodes. Leaning the window forwards keeps every node inside the palette's
  // own family while still separating neighbours.
  const span = 100.0;
  const skew = -32.0;
  final coursePalette = [
    for (var i = 0; i < courseCount; i++)
      () {
        final t = (i * 0.6180339887) % 1.0;
        final hue = palette.primaryHue + skew + t * span;
        return isDark
            ? _tone(hue, 0.78 * c, 0.64)
            : _tone(hue, 0.82 * c, _isLuminousHue(hue) ? 0.50 : 0.42);
      }(),
  ];

  final extras = VarnamalaColors(
    scene: palette.scene,
    info: accent(palette.infoHue),
    success: success,
    warning: warning,
    danger: danger,
    violet: accent(palette.violetHue),
    shadowTint: primary,
    cardEdge: cardEdge,
    pathGradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: lagoon && !isDark
          ? const [Color(0xFFEFFCFB), Color(0xFFB6F0FC), Color(0xFF96E2F4)]
          : orbit && isDark
          ? const [Color(0xFF151733), Color(0xFF303262), Color(0xFF191B39)]
          : isDark
          ? const [Color(0xFF0B2032), Color(0xFF10374C), Color(0xFF0D293C)]
          : [
              _tone(palette.neutralHue, 0.40 * nc, 0.985),
              _tone(palette.neutralHue, 0.42 * nc, 0.968),
              _tone(palette.neutralHue, 0.44 * nc, 0.952),
            ],
      stops: const [0.0, 0.5, 1.0],
    ),
    coursePalette: coursePalette,
  );

  final text = _textTheme(onSurface, onSurfaceVariant, hint);
  final primaryButton = raisedButtonStyle(
    fill: primary,
    label: onColorFor(primary),
    disabledFill: surfaceContainerHighest,
    disabledLabel: onSurfaceVariant,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: appFontFamily,
    brightness: brightness,
    primaryColor: primary,
    scaffoldBackgroundColor: scaffold,
    colorScheme: colorScheme,
    // Material's own ripple floods whatever was tapped with grey, which on a
    // dark card reads as a flash. A press is a light tint in the palette's
    // colour instead, and buttons sink.
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: primary.withValues(alpha: .08),
    hoverColor: primary.withValues(alpha: .05),
    focusColor: primary.withValues(alpha: .12),
    extensions: [extras],
    filledButtonTheme: FilledButtonThemeData(style: primaryButton),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surface,
      indicatorColor: Color.alphaBlend(
        primary.withValues(alpha: isDark ? .2 : .14),
        surface,
      ),
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.medium)),
      ),
      height: 74,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? onPrimaryContainer
              : onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          inherit: false,
          fontFamily: appFontFamily,
          color: states.contains(WidgetState.selected)
              ? onPrimaryContainer
              : onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
      elevation: 0,
    ),

    textTheme: text,

    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      backgroundColor: scaffold,
      foregroundColor: onSurface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: text.titleLarge,
      iconTheme: IconThemeData(color: primary),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: surface,
      surfaceTintColor: Colors.transparent,
      shape: RaisedBorder(
        side: BorderSide(color: outlineVariant, width: 1.5),
        edge: cardEdge,
        radius: AppRadius.large,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButton),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: text.labelLarge?.copyWith(fontSize: 16),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: raisedButtonStyle(
        fill: surface,
        label: primary,
        disabledFill: surfaceContainerHighest,
        disabledLabel: onSurfaceVariant,
        edge: cardEdge,
        side: BorderSide(color: outlineVariant, width: 1.5),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelStyle: text.labelLarge,
      unselectedLabelStyle: text.labelLarge,
      labelColor: primary,
      unselectedLabelColor: onSurfaceVariant,
      dividerColor: outlineVariant,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceContainerHigh,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: BorderSide(color: outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        borderSide: BorderSide(color: danger, width: 2),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: primary,
      linearTrackColor: outlineVariant,
      borderRadius: BorderRadius.circular(AppRadius.round),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: onColorFor(primary),
      elevation: 4,
    ),
    dividerTheme: DividerThemeData(color: outlineVariant, thickness: 1),
    // The default desktop scrollbar is a hard grey slab. This one is a slim
    // rounded thumb in the palette's own ink, inset from the edge, that grows
    // and darkens under the pointer.
    scrollbarTheme: ScrollbarThemeData(
      thumbVisibility: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.dragged),
      ),
      thickness: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.dragged)
            ? 9
            : 5,
      ),
      radius: const Radius.circular(AppRadius.round),
      crossAxisMargin: 3,
      mainAxisMargin: 6,
      interactive: true,
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.dragged)) {
          return primary.withValues(alpha: 0.75);
        }
        if (states.contains(WidgetState.hovered)) {
          return primary.withValues(alpha: 0.55);
        }
        return onSurfaceVariant.withValues(alpha: 0.28);
      }),
      trackColor: const WidgetStatePropertyAll(Colors.transparent),
      trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: inverseSurface,
      contentTextStyle: TextStyle(
        inherit: false,
        fontFamily: appFontFamily,
        color: onInverseSurface,
        fontSize: 14,
      ),
      actionTextColor: inversePrimary,
      // Floating so it reads as a message that arrived, not as a strip welded
      // to the bottom of the window. The width cap that keeps it from becoming
      // a banner on a desktop is applied in `Words625App` (now `VarnamalaApp`), which is the first
      // place that can see how wide the window actually is.
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      elevation: 6,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.small),
        border: Border.all(color: outlineVariant),
      ),
      textStyle: TextStyle(
        inherit: false,
        fontFamily: appFontFamily,
        color: onSurface,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      waitDuration: const Duration(milliseconds: 650),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: primaryContainer,
        selectedForegroundColor: onPrimaryContainer,
        side: BorderSide(color: outlineVariant, width: 1.5),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surfaceContainer,
      selectedColor: primaryContainer,
      labelStyle: TextStyle(
        inherit: false,
        fontFamily: appFontFamily,
        color: onSurface,
        fontSize: 14,
      ),
      secondaryLabelStyle: TextStyle(
        inherit: false,
        fontFamily: appFontFamily,
        color: onColorFor(primaryContainer),
        fontSize: 14,
      ),
      side: BorderSide(color: outlineVariant),
      iconTheme: IconThemeData(color: extras.info),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: extras.info,
      textColor: onSurface,
      titleTextStyle: TextStyle(
        inherit: false,
        fontFamily: appFontFamily,
        color: onSurface,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
      subtitleTextStyle: TextStyle(
        inherit: false,
        fontFamily: appFontFamily,
        color: onSurfaceVariant,
        fontSize: 14,
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: primary,
      selectionColor: primary.withValues(alpha: 0.35),
      selectionHandleColor: primary,
    ),
  );
}
