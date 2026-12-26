// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_route/annotations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

// Project imports:
import 'package:words625/application/language_provider.dart';
import 'package:words625/core/language_info.dart';
import 'package:words625/core/responsive.dart';
import 'package:words625/core/upcoming_language.dart';
import 'package:words625/courses/courses.dart';
import 'package:words625/views/choose_language/components/app_bar.dart';
import 'package:words625/views/choose_language/components/continue_button.dart';
import 'package:words625/views/choose_language/components/upcoming_language_tile.dart';
import 'package:words625/views/choose_language/components/upcoming_languages_header.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/scene_panel.dart';

@RoutePage()
class LangChoicePage extends StatelessWidget {
  const LangChoicePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Two columns on a phone, more as the window grows, rather than two tiles
    // blown up to fill an iPad. Shared by the open and coming-soon grids.
    final grid = SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 210,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      mainAxisExtent: 108 + MediaQuery.textScalerOf(context).scale(84),
    );
    return Scaffold(
      appBar: const ChooseLanguageAppbar(),
      body: ContentBounds(
        maxWidth: ContentWidth.grid,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 4),
              ScenePanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What do you want to learn?',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'For English speakers',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverGrid.builder(
                      gridDelegate: grid,
                      itemCount: supportedLanguages.length,
                      itemBuilder: (context, index) =>
                          LanguageOptionTile(supportedLanguages[index]),
                    ),
                    const SliverToBoxAdapter(child: UpcomingLanguagesHeader()),
                    SliverGrid.builder(
                      gridDelegate: grid,
                      itemCount: upcomingLanguages.length,
                      itemBuilder: (context, index) =>
                          UpcomingLanguageTile(upcomingLanguages[index]),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const ContinueButton(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class LanguageOptionTile extends StatelessWidget {
  const LanguageOptionTile(this.info, {Key? key}) : super(key: key);

  final LanguageInfo info;

  @override
  Widget build(BuildContext context) {
    // Only whether *this* tile is the chosen one: a tap then rebuilds the tile
    // losing the selection and the tile gaining it, not all thirteen.
    final isSelected = context.select<LanguageProvider, bool>(
      (languageState) =>
          languageState.canConfirmSelection &&
          languageState.selectedLanguage == info.language,
    );

    return Semantics(
      selected: isSelected,
      button: true,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: isSelected
            ? Theme.of(context).colorScheme.primaryContainer
            : null,
        shape: isSelected
            ? context.appCardShape(accent: context.appAccent)
            : null,
        child: InkWell(
          onTap: () {
            context.read<LanguageProvider>().setLanguage(info.language);
            // Start the download now, so it is usually finished by the time
            // the learner reaches Continue.
            courseRepository.prefetch(info.language);
          },
          child: Stack(
            alignment: Alignment.center,
            fit: StackFit.expand,
            children: [
              if (isSelected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 20,
                    color: context.appAccent,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 7),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(info.emblem, width: 52, height: 52),
                    const SizedBox(height: 10),
                    Text(
                      info.englishName,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.nativeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appTextSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.region,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: context.appTextSecondary.withValues(alpha: 0.82),
                        fontSize: 11,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
