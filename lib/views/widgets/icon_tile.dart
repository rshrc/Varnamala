import 'package:flutter/material.dart';
import 'package:words625/views/theme.dart';

/// An icon on a soft square of its own colour, at the start of a card.
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {required this.accent, this.size = 46, super.key});

  final IconData icon;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: context.appTint(accent, .16),
      borderRadius: BorderRadius.circular(AppRadius.medium),
    ),
    child: Icon(icon, color: accent, size: size * .54),
  );
}
