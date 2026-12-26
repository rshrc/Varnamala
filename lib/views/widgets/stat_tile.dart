import 'package:flutter/material.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/stat_art.dart';

/// One number worth showing off, on a card tinted with its own accent.
class StatTile extends StatelessWidget {
  const StatTile({
    required this.icon,
    required this.accent,
    required this.value,
    required this.label,
    super.key,
  });

  /// A tile for something the learner earns, with its own drawing and colour.
  StatTile.art(
    StatArt art, {
    required this.value,
    required this.label,
    super.key,
  }) : icon = art.icon(size: 36),
       accent = art.color;

  /// An [Icon] takes the accent and size of the tile.
  final Widget icon;
  final Color accent;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      // A warm tint over a night sky only turns brown, so dark tiles stay plain
      // and let the drawing and the edge carry the colour.
      color: Theme.of(context).brightness == Brightness.dark
          ? null
          : context.appTint(accent, .12),
      shape: context.appCardShape(accent: accent, depth: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        child: Row(
          children: [
            IconTheme(
              data: IconThemeData(color: accent, size: 32),
              child: icon,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(value, maxLines: 1, style: text.titleLarge),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two or three [StatTile]s side by side, at one height.
class StatRow extends StatelessWidget {
  const StatRow(this.tiles, {super.key});

  final List<StatTile> tiles;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [for (final tile in tiles) Expanded(child: tile)],
    ),
  );
}
