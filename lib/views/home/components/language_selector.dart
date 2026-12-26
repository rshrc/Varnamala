import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';
import 'package:words625/core/language_info.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/routing/routing.gr.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/theme.dart';

/// The language being learned, as a letter of its script. Opens the picker.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  static const double width = 76;

  @override
  Widget build(BuildContext context) {
    return PreferenceBuilder<String>(
      preference: getIt<AppPrefs>().currentLanguage,
      builder: (context, name) {
        final info = languageInfoByName(name);
        return Tooltip(
          message: 'Change language',
          child: Semantics(
            button: true,
            label: 'Learning ${info.englishName}. Change language',
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.large),
              onTap: () => context.router.push(const LangChoiceRoute()),
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Row(
                  children: [
                    SvgPicture.asset(info.emblem, width: 36, height: 36),
                    Icon(
                      Icons.expand_more_rounded,
                      size: 24,
                      color: context.appTextSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
