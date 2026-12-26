import 'package:flutter/material.dart';
import 'package:words625/views/widgets/icon_tile.dart';

/// A card with an icon, a title and something to do about it.
class ActionCard extends StatelessWidget {
  const ActionCard({
    required this.icon,
    required this.accent,
    required this.title,
    this.subtitle,
    this.trailing,
    this.below,
    this.onTap,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    super.key,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String? subtitle;

  /// A button or a chevron, at the end of the row.
  final Widget? trailing;

  /// Sits under the subtitle, such as a progress bar.
  final Widget? below;
  final VoidCallback? onTap;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 17),
          child: Row(
            children: [
              IconTile(icon, accent: accent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleMedium),
                    if (subtitle case final subtitle?)
                      Text(subtitle, style: text.bodyMedium),
                    if (below case final below?) ...[
                      const SizedBox(height: 10),
                      below,
                    ],
                  ],
                ),
              ),
              if (trailing case final trailing?) ...[
                const SizedBox(width: 10),
                trailing,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
