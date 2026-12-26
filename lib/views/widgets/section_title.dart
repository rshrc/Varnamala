import 'package:flutter/material.dart';

/// The heading above a group of cards, with an optional action on the right.
class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    this.subtitle,
    this.action,
    this.padding = const EdgeInsets.fromLTRB(16, 24, 16, 10),
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? action;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleLarge),
                if (subtitle case final subtitle?)
                  Text(subtitle, style: text.bodyMedium),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
