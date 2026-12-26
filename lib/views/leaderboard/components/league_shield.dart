import 'package:flutter/material.dart';
import 'package:words625/views/theme.dart';

/// The crest of one league, in that league's colour.
class LeagueShield extends StatelessWidget {
  const LeagueShield(this.league, {this.size = 76, super.key});

  final String league;
  final double size;

  static Color colorOf(String league) => switch (league) {
    'bronze' => VarnamalaTheme.leagueBronze,
    'silver' => VarnamalaTheme.leagueSilver,
    'gold' => VarnamalaTheme.leagueGold,
    'amethyst' => VarnamalaTheme.leagueAmethyst,
    'pearl' => VarnamalaTheme.leaguePearl,
    'ruby' => VarnamalaTheme.leagueRuby,
    'emerald' => VarnamalaTheme.leagueEmerald,
    _ => VarnamalaTheme.leagueDiamond,
  };

  @override
  Widget build(BuildContext context) {
    final color = colorOf(league);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: Offset(0, size * .05),
            child: Icon(
              Icons.shield_rounded,
              size: size,
              color: edgeColorFor(color),
            ),
          ),
          Icon(Icons.shield_rounded, size: size, color: color),
          Icon(Icons.star_rounded, size: size * .46, color: Colors.white),
        ],
      ),
    );
  }
}
