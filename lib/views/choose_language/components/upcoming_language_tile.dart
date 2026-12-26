// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/flutter_svg.dart';

// Project imports:
import 'package:words625/core/external_links.dart';
import 'package:words625/core/upcoming_language.dart';
import 'package:words625/views/theme.dart';

/// Drains the colour from the emblem, so a language that cannot be chosen yet
/// does not look like one that can.
const ColorFilter _greyscale = ColorFilter.matrix([
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0, //
]);

/// A coming-soon language in the picker: greyed out, never selectable. A tap
/// says so, and asks anybody who speaks it to help build the course.
class UpcomingLanguageTile extends StatelessWidget {
  const UpcomingLanguageTile(this.info, {super.key});

  final UpcomingLanguage info;

  void _explain(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${info.englishName} is coming soon. Speak it? Help build the course.',
          ),
          action: SnackBarAction(
            label: 'Help',
            onPressed: () => launchExternalLink(
              context,
              contributingUri,
              source: 'language_picker_upcoming',
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final dim = context.appTextSecondary;
    return Semantics(
      button: true,
      enabled: false,
      label: '${info.englishName}, coming soon',
      excludeSemantics: true,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        color: Theme.of(context).colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.45),
        child: InkWell(
          onTap: () => _explain(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 7),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Opacity(
                  opacity: 0.55,
                  child: ColorFiltered(
                    colorFilter: _greyscale,
                    child: SvgPicture.asset(info.emblem, width: 52, height: 52),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  info.englishName,
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: dim),
                ),
                const SizedBox(height: 2),
                Text(
                  info.nativeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: dim.withValues(alpha: 0.82),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  info.region,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: dim.withValues(alpha: 0.66),
                    fontSize: 11,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
