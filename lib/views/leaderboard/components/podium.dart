import 'package:words625/views/theme.dart';
import 'package:flutter/widgets.dart';

/// The three places that win a medal, in their own metal.
enum Podium {
  gold('First place', VarnamalaTheme.leagueGold),
  silver('Second place', VarnamalaTheme.leagueSilver),
  bronze('Third place', VarnamalaTheme.leagueBronze);

  const Podium(this.label, this.color);

  final String label;
  final Color color;

  static Podium? forRank(int rank) =>
      rank >= 1 && rank <= values.length ? values[rank - 1] : null;
}
